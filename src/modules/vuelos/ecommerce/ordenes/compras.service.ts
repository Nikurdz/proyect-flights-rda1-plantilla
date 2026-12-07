import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import type { AuthClaims } from '../../auth/token.service';
import { mapBookingUniqueViolation } from '../../common/db-errors';
import { DomainEventBus } from '../../common/domain-event-bus';
import { ProblemDetailsBody, ProblemDetailsException } from '../../common/problem-details.exception';
import type { BookingRequestDto } from '../../dto/booking.dto';
import { BookingsService } from '../../services/bookings.service';
import { IdempotencyService, SagaOutcome } from '../../services/idempotency.service';
import { OffersService } from '../../services/offers.service';
import { formatAmount } from '../common/moneda.util';
import { FacturacionService } from '../facturacion/facturacion.service';
import { SlidingWindowLimiter, assertWithinLimit } from '../common/rate-limiter';
import { Mercado } from '../mercados/entities/mercado.entity';
import type { SagaTrace } from '../observabilidad/sagas-registro.service';
import { SagasRegistroService } from '../observabilidad/sagas-registro.service';
import { MercadosService } from '../mercados/mercados.service';
import { Oferta } from '../ofertas/entities/oferta.entity';
import { OfertasService } from '../ofertas/ofertas.service';
import { Pago } from '../pagos/entities/pago.entity';
import { PagosService, ResultadoAutorizacion } from '../pagos/pagos.service';
import { CompraDto } from './dto/ordenes.dto';
import { Orden } from './entities/orden.entity';
import { OrdenesService } from './ordenes.service';
import { conSpan, poner } from '../../common/tracing';
import { actorOf, currentCorrelationId } from '../../common/correlation';

const ROUTE_COMPRA = 'POST /ofertas/{id}/compra';

/** A short, PII-free reason for a failure: the problem code when there is one, else the error message. */
const motivoDe = (error: unknown): string =>
  error instanceof ProblemDetailsException ? String((error.getResponse() as ProblemDetailsBody).code) : error instanceof Error ? error.message.slice(0, 200) : 'unknown_error';

const problem = (status: HttpStatus, code: ProblemDetailsBody['code'], title: string, detail: string): ProblemDetailsBody => ({
  type: `https://api.booking-hub.com/errors/${code.toLowerCase().replace(/_/g, '-')}`,
  title,
  status,
  code,
  detail,
});

/**
 * The purchase saga (SRS §8.4): revalidate -> authorise payment -> create the order and issue the
 * booking -> capture, or compensate (void the authorisation) if issuance fails (RN-19).
 *
 * It is a saga rather than one transaction because it crosses an external system (the payment
 * gateway): the database work that must be atomic (order + booking + tickets + hold) is one
 * transaction, while the gateway calls around it are individually compensable.
 *
 * It is resumable by state: whatever a crashed attempt left behind (an offer lock, an authorised
 * payment, an issued order) is recognised on retry and completed, never repeated, so a retry cannot
 * charge twice or issue twice.
 */
@Injectable()
export class ComprasService {
  private readonly logger = new Logger(ComprasService.name);
  // Card testing: a customer has no reason to attempt more than a handful of payments a minute.
  private readonly purchaseLimiter = new SlidingWindowLimiter(10, 60_000);

  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
    private readonly ofertas: OfertasService,
    private readonly pagos: PagosService,
    private readonly ordenes: OrdenesService,
    private readonly facturacion: FacturacionService,
    private readonly sagasRegistro: SagasRegistroService,
    private readonly mercados: MercadosService,
    private readonly bookings: BookingsService,
    private readonly gdsOffers: OffersService,
    private readonly idempotency: IdempotencyService,
    private readonly events: DomainEventBus,
  ) {}

  /**
   * One purchase attempt. A business outcome (success, declined card, rejected by fraud, issuance
   * failed and compensated) is stored under the Idempotency-Key and replayed verbatim (RF-PAY-008);
   * a precondition failure (incomplete offer, price changed, expired) is not, so the client can fix
   * it and retry with the same key.
   */
  async comprar(auth: AuthClaims, ofertaId: string, dto: CompraDto, key: string): Promise<SagaOutcome & { replayed: boolean }> {
    // The automatic HTTP span gets the ids that link it to logs and to the audit trail (never names, contact or payment data).
    poner({ 'app.correlation_id': currentCorrelationId(), 'app.actor.tipo': actorOf(auth)?.tipo, 'compra.oferta_id': ofertaId, 'compra.idempotency_key': key });
    await conSpan('compra.limite_intentos', {}, () => assertWithinLimit(this.purchaseLimiter, `buy:${auth.ownerId}`, 'Too many purchase attempts'));
    const { outcome, replayed } = await this.idempotency.executeSaga(
      { key, route: ROUTE_COMPRA, ownerId: auth.ownerId, body: { ofertaId, ...dto } },
      () => this.saga(auth, ofertaId, dto, key),
    );
    poner({ 'compra.idempotente_replay': replayed });
    return { ...outcome, replayed };
  }

  private saga(auth: AuthClaims, ofertaId: string, dto: CompraDto, key: string): Promise<SagaOutcome> {
    return conSpan('compra.saga', { attrs: { 'compra.oferta_id': ofertaId } }, async (span) => {
      const outcome = await this.sagaInterna(auth, ofertaId, dto, key);
      const ok = outcome.status === HttpStatus.CREATED;
      const body = outcome.body as { code?: string; numeroOrden?: string; pnr?: string };
      poner(
        { 'compra.resultado': ok ? 'COMPLETADA' : body?.code === 'ISSUANCE_FAILED_COMPENSATED' ? 'COMPENSADA' : 'FALLIDA', ...(ok ? { 'compra.orden_numero': body?.numeroOrden, 'compra.pnr': body?.pnr } : { 'error.code': body?.code }) },
        span,
      );
      return outcome;
    });
  }

  private async sagaInterna(auth: AuthClaims, ofertaId: string, dto: CompraDto, key: string): Promise<SagaOutcome> {
    // Resume: an offer that already became an issued order answers with that order (a retry after a lost response).
    const existente = await this.ordenes.deOferta(ofertaId);
    poner({ 'compra.reanudada': !!existente });
    if (existente) {
      if (existente.ownerId !== auth.ownerId) {
        throw new ProblemDetailsException(HttpStatus.FORBIDDEN, 'FORBIDDEN', 'Offer belongs to another user', 'You do not have access to this offer.');
      }
      if (existente.estado !== 'EMITIDA') {
        throw new ProblemDetailsException(HttpStatus.CONFLICT, 'INVALID_STATE_TRANSITION', 'The offer already has an order', `Its order is ${existente.estado}.`);
      }
      await this.asegurarCaptura(ofertaId);
      return { status: HttpStatus.CREATED, body: await this.ordenes.vista(existente) };
    }

    // --- preconditions (thrown, never stored under the key) ---
    const { mercado } = await conSpan('compra.precondiciones', {}, async (span) => {
      const o = await this.ofertas.cargarVigente(auth, ofertaId);
      const m = await this.mercados.requerirActivo(o.mercado);
      this.validarMedio(m, dto);
      poner({ 'compra.moneda': o.moneda, 'compra.total_minor': Number(o.totalMinor) }, span);
      return { mercado: m };
    });

    // Take the offer first, so everything after (price re-check included) runs while no other
    // attempt can touch it. The loser of a race finds the winner's order instead of failing.
    let bloqueada: Oferta;
    try {
      bloqueada = await conSpan('compra.bloquear_oferta', {}, () => this.ofertas.bloquearParaPago(auth, ofertaId));
    } catch (error) {
      const resuelta = await this.ordenes.deOferta(ofertaId);
      if (resuelta?.estado === 'EMITIDA' && resuelta.ownerId === auth.ownerId) {
        return { status: HttpStatus.CREATED, body: await this.ordenes.vista(resuelta) };
      }
      throw error;
    }

    const traza = await this.sagasRegistro.iniciar('COMPRA', ofertaId, auth.ownerId);
    try {
      // RF-CRT-003 / RN-12: price and availability are re-checked right before charging.
      await conSpan('REVALIDAR_PRECIO', { attrs: { 'compra.moneda': bloqueada.moneda, 'compra.total_minor': Number(bloqueada.totalMinor) } }, async () => {
        await this.ofertas.revalidarBloqueada(bloqueada);
        // A seat taken by someone else is reported before any charge, so the customer can pick another.
        await this.ofertas.verificarAsientos(bloqueada, bloqueada.datosPasajeros!.pasajeros);
      });
      await traza.paso('REVALIDAR_PRECIO', 'OK');
      return await this.cobrarYEmitir(bloqueada, mercado, dto, key, traza);
    } catch (error) {
      const motivo = motivoDe(error);
      await traza.paso('INTERRUMPIDA', 'ERROR', motivo);
      await traza.finalizar('FALLIDA', motivo);
      // An unexpected failure outside the compensated paths: free the offer so a retry can proceed.
      // Any authorised payment stays recorded and the retry resumes with it instead of charging again.
      await this.ofertas.liberarPago(ofertaId, 'ABIERTA').catch((releaseError: unknown) =>
        this.logger.error(`Could not release offer ${ofertaId}: ${releaseError instanceof Error ? releaseError.message : String(releaseError)}`),
      );
      throw error;
    }
  }

  private async cobrarYEmitir(oferta: Oferta, mercado: Mercado, dto: CompraDto, key: string, traza: SagaTrace): Promise<SagaOutcome> {
    // Resume: a previous attempt may have got as far as an authorised payment.
    let pago = await this.pagos.autorizadoDeOferta(oferta.ofertaId);

    if (!pago) {
      const resultado = await conSpan('AUTORIZAR_PAGO', { attrs: { 'pago.metodo': dto.medio.tipo, 'pago.cuotas': dto.cuotas ?? 1, 'pago.pasarela': 'simulada' } }, async (span) => {
        const r = await this.pagos.autorizar({
          ofertaId: oferta.ofertaId,
          ownerId: oferta.ownerId,
          mercado,
          montoMinor: oferta.totalMinor,
          medio: { token: dto.medio.token, marca: dto.medio.marca },
          cuotas: dto.cuotas ?? 1,
          claveIdempotencia: key,
        });
        poner(r.ok ? { 'pago.id': r.pago.pagoId, 'pago.estado': r.pago.estado } : { 'pago.rechazo.codigo': (r as Extract<ResultadoAutorizacion, { ok: false }>).codigo }, span);
        return r;
      });

      if (!resultado.ok) {
        // Narrowing on a boolean discriminant needs strictNullChecks, which this template turns off.
        const rechazo = resultado as Extract<ResultadoAutorizacion, { ok: false }>;
        // RF-PAY-009: the offer stays valid for another payment method for the time left.
        await this.ofertas.liberarPago(oferta.ofertaId, 'ABIERTA');
        await traza.paso('AUTORIZAR_PAGO', 'ERROR', rechazo.codigo);
        await traza.finalizar('FALLIDA', rechazo.codigo);
        return {
          status: HttpStatus.PAYMENT_REQUIRED,
          body: problem(HttpStatus.PAYMENT_REQUIRED, rechazo.codigo, rechazo.codigo === 'PAYMENT_DECLINED' ? 'Payment declined' : 'Payment rejected', rechazo.detalle),
        };
      }
      pago = resultado.pago;
    }
    await traza.paso('AUTORIZAR_PAGO', 'OK');

    // Order + booking + tickets + hold + offer state change as ONE transaction: all or nothing.
    let emision: { orden: Orden; outcome: Awaited<ReturnType<BookingsService['createBookingWithin']>> };
    try {
      emision = await conSpan('EMITIR_ORDEN', { attrs: { 'db.system': 'postgresql' } }, (span) =>
        this.dataSource.transaction(async (manager) => {
          const orden = await conSpan('orden.crear_pagada', {}, () => this.ordenes.crearPagada(manager, oferta));
          const outcome = await conSpan('booking.crear', {}, () => this.bookings.createBookingWithin(manager, oferta.ownerId, this.aSolicitudGds(oferta, pago!)));
          await conSpan('orden.marcar_emitida', {}, () => this.ordenes.marcarEmitida(manager, orden, outcome.response));
          await conSpan('factura.emitir', {}, () => this.facturacion.emitir(manager, orden, oferta));
          await this.pagos.asociarOrden(manager, pago!.pagoId, orden.ordenId);
          await this.ofertas.marcarPagada(manager, oferta.ofertaId);
          poner({ 'emision.tiene_factura': true }, span);
          return { orden, outcome };
        }),
      );
    } catch (error) {
      await traza.paso('EMITIR_ORDEN', 'ERROR', motivoDe(error));
      return this.compensar(oferta, pago, error, traza);
    }
    await traza.paso('EMITIR_ORDEN', 'OK', emision.orden.numeroOrden);

    pago.ordenId = emision.orden.ordenId;
    await this.bookings.announceConfirmed(oferta.ownerId, emision.outcome);
    await conSpan('CAPTURAR_PAGO', { attrs: { 'pago.id': pago.pagoId, 'pago.pasarela': 'simulada' } }, async (span) => {
      await this.pagos.capturar(pago);
      poner({ 'pago.estado': pago.estado }, span);
    });
    await traza.paso('CAPTURAR_PAGO', 'OK');
    await conSpan('ANUNCIAR_EMISION', {}, () => this.publicarEmision(emision.orden, mercado));
    await traza.paso('ANUNCIAR_EMISION', 'OK');
    await traza.finalizar('COMPLETADA');

    return { status: HttpStatus.CREATED, body: await this.ordenes.vista(emision.orden) };
  }

  /**
   * Announces an issued order (the confirmation e-mail hangs off it). Public because there is no
   * outbox: ReconciliacionService calls it again for an order whose announcement never produced a
   * notification (a crash between commit and publish), and the notification consumer is idempotent.
   */
  async publicarEmision(orden: Orden, mercado: Mercado): Promise<void> {
    const vista = await this.ordenes.vista(orden);
    await this.events.publish(
      'OrdenEmitida',
      orden.ordenId,
      {
        ordenId: orden.ordenId,
        numeroOrden: orden.numeroOrden,
        pnr: orden.pnr,
        clienteId: orden.clienteId,
        ownerId: orden.ownerId,
        correo: orden.contacto.correo,
        idioma: mercado.idiomaPorDefecto,
        total: `${formatAmount(orden.totalMinor, orden.moneda)} ${orden.moneda}`,
        itinerarios: vista.itinerarios.map((t) => ({ numeroVuelo: t.numeroVuelo, origen: t.origen, destino: t.destino, salida: t.salida, llegada: t.llegada, familia: t.familia })),
        pasajeros: vista.pasajeros.map((p) => ({ nombres: p.nombres, apellidos: p.apellidos, tipo: p.tipo, eTicket: p.eTicket })),
      },
      { market: mercado.codigo },
    );
  }

  /**
   * RN-19: the charge was authorised but the ticket could not be issued, so the authorisation is
   * voided, the failed attempt is recorded, and the customer is told what happened.
   */
  private async compensar(oferta: Oferta, pago: Pago, rawError: unknown, traza: SagaTrace): Promise<SagaOutcome> {
    // A seat/locator race surfaces as a bare unique violation: report it as the typed problem it is.
    const error = mapBookingUniqueViolation(rawError);
    const known = error instanceof ProblemDetailsException ? error : null;
    const motivo = known ? (known.getResponse() as ProblemDetailsBody).code : 'unexpected_error';
    if (!known) {
      this.logger.error(`Issuance failed for offer ${oferta.ofertaId}: ${error instanceof Error ? (error.stack ?? error.message) : String(error)}`);
    }

    poner({ 'error.code': motivo });
    const anulado = await conSpan('ANULAR_PAGO', { attrs: { 'pago.id': pago.pagoId } }, () => this.pagos.anular(pago));
    await traza.paso('ANULAR_PAGO', 'COMPENSADO', anulado ? 'anulada' : 'anulación pendiente');
    const fallida = await conSpan('REGISTRAR_ORDEN_FALLIDA', {}, () => this.ordenes.registrarFallida(oferta, pago, motivo));
    await traza.paso('REGISTRAR_ORDEN_FALLIDA', 'OK', fallida.numeroOrden);
    await traza.finalizar('COMPENSADA', motivo);
    await this.bookings.announceFailed(oferta.ownerId, oferta.holdId, motivo);

    // If the inventory hold survived the failure the customer can simply try again.
    const hold = await this.gdsOffers.getHoldStatus(oferta.ownerId, oferta.holdId).catch(() => null);
    await this.ofertas.liberarPago(oferta.ofertaId, hold?.status === 'HELD' ? 'ABIERTA' : 'VENCIDA');

    // Everything above is already recorded: a market that vanished since the lock must not turn a
    // compensated failure into an exception (the key would be released and a retry would record a second one).
    const idioma = await this.mercados.obtener(oferta.mercado).then((m) => m.idiomaPorDefecto).catch(() => 'es');
    await this.events
      .publish(
        'OrdenFallidaCompensada',
        fallida.ordenId,
        { ordenId: fallida.ordenId, numeroOrden: fallida.numeroOrden, correo: fallida.contacto.correo, idioma, motivo },
        { market: oferta.mercado },
      )
      .catch((publishError: unknown) =>
        this.logger.error(`Could not announce failed order ${fallida.numeroOrden}: ${publishError instanceof Error ? publishError.message : String(publishError)}`),
      );

    const status = known ? known.getStatus() : HttpStatus.BAD_GATEWAY;
    return {
      status,
      body: problem(
        status,
        'ISSUANCE_FAILED_COMPENSATED',
        'Ticket issuance failed; payment released',
        anulado
          ? `Order ${fallida.numeroOrden} could not be issued (${motivo}). The payment authorisation was released and you were not charged.`
          : `Order ${fallida.numeroOrden} could not be issued (${motivo}). You will not be charged: the payment authorisation is being released and will disappear shortly.`,
      ),
    };
  }

  /** An issued order whose payment was never captured (a crash after issuing): finish the capture. */
  private async asegurarCaptura(ofertaId: string): Promise<void> {
    const pago = await this.pagos.autorizadoDeOferta(ofertaId);
    if (pago && (pago.estado === 'AUTORIZADO' || pago.estado === 'CAPTURA_PENDIENTE')) {
      await this.pagos.capturar(pago);
    }
  }

  /** RF-PAY-001/002/010: the brand and the instalment plan must be ones the market offers for tickets. */
  private validarMedio(mercado: Mercado, dto: CompraDto): void {
    const medio = mercado.mediosPago.find((m) => m.tipo === dto.medio.tipo && m.productos.includes('PASAJE'));
    if (!medio || !medio.marcas.includes(dto.medio.marca)) {
      throw new ProblemDetailsException(
        HttpStatus.UNPROCESSABLE_ENTITY,
        'PAYMENT_METHOD_NOT_ALLOWED',
        'Payment method not available in this market',
        `The market "${mercado.codigo}" accepts: ${medio ? medio.marcas.join(', ') : 'no card brands for tickets'}.`,
        [{ name: 'medio.marca', reason: 'not accepted in this market' }],
      );
    }
    if (!medio.cuotasPermitidas.includes(dto.cuotas ?? 1)) {
      throw new ProblemDetailsException(
        HttpStatus.UNPROCESSABLE_ENTITY,
        'PAYMENT_METHOD_NOT_ALLOWED',
        'Instalment plan not available',
        `Instalments allowed: ${medio.cuotasPermitidas.join(', ')}.`,
        [{ name: 'cuotas', reason: 'not offered in this market' }],
      );
    }
  }

  private aSolicitudGds(oferta: Oferta, pago: Pago): BookingRequestDto {
    const datos = oferta.datosPasajeros!;
    return {
      holdId: oferta.holdId,
      passengers: datos.pasajeros.map((p) => ({
        passengerId: p.id,
        passengerType: p.tipo,
        associatedAdultId: p.asociadoA,
        firstName: p.nombres,
        lastName: p.apellidos,
        documentType: p.documento.tipo,
        documentNumber: p.documento.numero,
        nationality: p.nacionalidad,
        documentExpiryDate: p.documento.vencimiento,
        birthDate: p.fechaNacimiento,
        gender: p.genero,
        contact: { email: datos.contacto.correo, phone: datos.contacto.telefono },
        ...(p.asientos?.length ? { assignedSeats: p.asientos.map((a) => ({ segmentId: a.trayectoId, seatNumber: a.asiento })) } : {}),
      })),
      // The gateway's authorisation reference is the flight core's paymentReference.
      payment: { paymentReference: pago.autorizacionRef! },
    };
  }
}
