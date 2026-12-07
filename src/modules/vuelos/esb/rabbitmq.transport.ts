import { Inject, Injectable, Logger, OnModuleDestroy, OnModuleInit, Optional } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as amqp from 'amqplib';
import { bookingCloudEventToDomainEvent } from '../common/cloud-events';
import { DomainEvent, DomainEventBus, EventTransport } from '../common/domain-event-bus';
import { runWithCorrelation } from '../common/correlation';
import { runtimeMetrics } from '../common/runtime-metrics';
import { conSpan, poner } from '../common/tracing';
import { context, propagation, ROOT_CONTEXT, SpanKind } from '@opentelemetry/api';

export const AMQP_CONNECT = Symbol('AMQP_CONNECT');

export const EXCHANGE = 'booking.events';
export const DEAD_LETTER_EXCHANGE = 'booking.dlx';
export const Q_CONFIRMADAS = 'q.ordenes.confirmadas';
export const Q_COMPENSACION = 'q.sagas.compensacion';
export const Q_GENERAL = 'q.general';
export const Q_DEAD_LETTER = 'q.dead_letter';
/** Events Booking Prototipo publishes for the airline (contract v2 §8): payments and cancelled packages. */
export const Q_ENTRANTES = 'q.vuelos.entrantes';
export const ENTRANTES_ROUTING_KEYS = ['pagos.payment.confirmed', 'pagos.payment.failed', 'paquetes.package.cancelled'];
export const MAX_REINTENTOS = 3;
/** Messages in `q.dead_letter` above which `dlq.alerta` is logged (`DLQ_ALERT_THRESHOLD`). */
export const DLQ_ALERT_THRESHOLD_POR_DEFECTO = 10;
/** Every routing key the platform's events travel under: what a per-service queue (`RABBITMQ_SERVICE_QUEUE`) is bound to. */
export const TODAS_LAS_CLAVES = [Q_CONFIRMADAS, Q_COMPENSACION, Q_GENERAL, ...ENTRANTES_ROUTING_KEYS];

const CONFIRMADAS = new Set(['OrdenEmitida', 'ReservaExternaConfirmada', 'booking.confirmed', 'booking.ticket_issued']);
const COMPENSACION = new Set(['OrdenFallidaCompensada', 'ReservaExternaFallida', 'ReservaExternaCancelada', 'PagoAnulado', 'PagoRechazado', 'PagoReembolsado', 'booking.cancelled']);

/** The queue (and routing key) an event goes to: confirmations, compensations, or everything else. */
export function colaDe(type: string): string {
  return CONFIRMADAS.has(type) ? Q_CONFIRMADAS : COMPENSACION.has(type) ? Q_COMPENSACION : Q_GENERAL;
}

type Conexion = Awaited<ReturnType<typeof amqp.connect>>;
type Canal = Awaited<ReturnType<Conexion['createConfirmChannel']>>;
type ConectarFn = (url: string) => Promise<Conexion>;

/**
 * RabbitMQ behind the in-process bus. Without `RABBITMQ_URL` it does nothing and events stay in process. With it,
 * `DomainEventBus.publish` hands each event to the topology below and the consumers run when the broker delivers it:
 *
 *   exchange `booking.events` (direct) → `q.ordenes.confirmadas` | `q.sagas.compensacion` | `q.general`
 *   a message whose consumers fail is re-published up to 3 times, then dead-lettered to `q.dead_letter`.
 *
 * With `RABBITMQ_SERVICE_QUEUE` (a satellite container: `q.svc.auditoria`, `q.svc.notificaciones`, `q.svc.webhooks`) the process
 * does not consume those queues: it declares its OWN durable queue bound to the exchange under every routing key, so each
 * service receives a copy of every event and the replicas of one service compete for them. Same dead-letter exchange, same
 * retries (a retry goes back to the service's own queue, never to the others).
 *
 * Delivery is at least once and consumers are idempotent. If the broker is down, `publish` falls back to in-process
 * delivery, so an outage never loses an event nor fails a request.
 */
@Injectable()
export class RabbitMqTransport implements EventTransport, OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(RabbitMqTransport.name);
  private readonly url: string | undefined;
  /** Set in a satellite container: the only queue this process consumes. */
  private readonly colaServicio: string | undefined;
  private conexion: Conexion | null = null;
  private canal: Canal | null = null;
  private cerrando = false;
  private reconectar?: NodeJS.Timeout;
  private readonly umbralDlq: number;
  readonly contadores = { publicados: 0, consumidos: 0, reintentados: 0, muertos: 0 };

  constructor(
    private readonly bus: DomainEventBus,
    config: ConfigService,
    @Optional() @Inject(AMQP_CONNECT) private readonly conectar: ConectarFn = amqp.connect as unknown as ConectarFn,
  ) {
    this.url = config.get<string>('RABBITMQ_URL') || undefined;
    this.colaServicio = config.get<string>('RABBITMQ_SERVICE_QUEUE')?.trim() || undefined;
    const umbral = Number(config.get<string>('DLQ_ALERT_THRESHOLD'));
    this.umbralDlq = Number.isInteger(umbral) && umbral >= 0 ? umbral : DLQ_ALERT_THRESHOLD_POR_DEFECTO;
  }

  get activo(): boolean {
    return this.canal !== null;
  }

  async onModuleInit(): Promise<void> {
    if (!this.url) return;
    // The broker is optional infrastructure: the application starts even if it is not there yet, and keeps trying.
    await this.conectarYConsumir();
  }

  async onModuleDestroy(): Promise<void> {
    this.cerrando = true;
    if (this.reconectar) clearTimeout(this.reconectar);
    this.bus.setTransport(null);
    await this.canal?.close().catch(() => undefined);
    await this.conexion?.close().catch(() => undefined);
    this.canal = null;
    this.conexion = null;
  }

  async publicar(event: DomainEvent, reintentos = 0, colaPropia?: string): Promise<void> {
    if (!this.canal) throw new Error('RabbitMQ is not connected');
    const canal = this.canal;
    // A retry in a service queue goes straight back to it (the default exchange routes by queue name); anything else through the exchange.
    const [exchange, clave] = colaPropia ? ['', colaPropia] : [EXCHANGE, colaDe(event.type)];
    poner({ 'messaging.rabbitmq.destination.routing_key': clave });
    // W3C trace context travels in the AMQP headers (never in the body, so the event contracts do not change). A no-op without the SDK.
    const headers: Record<string, string | number> = { 'x-retries': reintentos };
    propagation.inject(context.active(), headers);
    await new Promise<void>((resolve, reject) => {
      canal.publish(exchange, clave, Buffer.from(JSON.stringify(event)), { persistent: true, contentType: 'application/json', messageId: event.id, type: event.type, headers }, (error) => (error ? reject(error) : resolve()));
    });
    if (reintentos === 0) this.contadores.publicados++;
  }

  private async conectarYConsumir(): Promise<void> {
    try {
      const conexion = await this.conectar(this.url!);
      conexion.on('error', (error: Error) => this.logger.warn(`RabbitMQ connection error: ${error.message}`));
      conexion.on('close', () => this.alCerrar());
      const canal = await conexion.createConfirmChannel();
      await canal.assertExchange(DEAD_LETTER_EXCHANGE, 'fanout', { durable: true });
      await canal.assertQueue(Q_DEAD_LETTER, { durable: true });
      await canal.bindQueue(Q_DEAD_LETTER, DEAD_LETTER_EXCHANGE, '');
      await canal.assertExchange(EXCHANGE, 'direct', { durable: true });
      await canal.prefetch(10);
      const servicio = this.colaServicio;
      if (servicio) {
        // A satellite service: one queue of its own that receives every event (its own copy), instead of the core's queues.
        await canal.assertQueue(servicio, { durable: true, arguments: { 'x-dead-letter-exchange': DEAD_LETTER_EXCHANGE } });
        for (const clave of TODAS_LAS_CLAVES) await canal.bindQueue(servicio, EXCHANGE, clave);
        await canal.consume(servicio, (mensaje) => void this.alRecibir(canal, mensaje, undefined, servicio));
      } else {
        for (const cola of [Q_CONFIRMADAS, Q_COMPENSACION, Q_GENERAL]) {
          await canal.assertQueue(cola, { durable: true, arguments: { 'x-dead-letter-exchange': DEAD_LETTER_EXCHANGE } });
          await canal.bindQueue(cola, EXCHANGE, cola);
          await canal.consume(cola, (mensaje) => void this.alRecibir(canal, mensaje));
        }
        // Events from Booking arrive as structured CloudEvents under their own routing keys.
        await canal.assertQueue(Q_ENTRANTES, { durable: true, arguments: { 'x-dead-letter-exchange': DEAD_LETTER_EXCHANGE } });
        for (const clave of ENTRANTES_ROUTING_KEYS) await canal.bindQueue(Q_ENTRANTES, EXCHANGE, clave);
        await canal.consume(Q_ENTRANTES, (mensaje) => void this.alRecibir(canal, mensaje, bookingCloudEventToDomainEvent));
      }
      this.conexion = conexion;
      this.canal = canal;
      this.bus.setTransport(this);
      this.logger.log(`RabbitMQ connected: events travel through ${EXCHANGE}`);
    } catch (error) {
      this.logger.warn(`RabbitMQ is not available (${error instanceof Error ? error.message : String(error)}); events stay in process. Retrying in 15 s.`);
      this.programarReintento();
    }
  }

  private alCerrar(): void {
    this.canal = null;
    this.conexion = null;
    this.bus.setTransport(null);
    if (this.cerrando) return;
    this.logger.warn('RabbitMQ connection closed; events are delivered in process until it comes back.');
    this.programarReintento();
  }

  private programarReintento(): void {
    if (this.cerrando) return;
    this.reconectar = setTimeout(() => void this.conectarYConsumir(), 15_000);
    this.reconectar.unref();
  }

  private async alRecibir(canal: Canal, mensaje: amqp.ConsumeMessage | null, convertir?: (crudo: unknown) => DomainEvent, colaPropia?: string): Promise<void> {
    if (!mensaje) return;
    // The producer's trace continues here (CONSUMER span, child of the `traceparent` header) and the event's correlation id is restored.
    const padre = propagation.extract(ROOT_CONTEXT, mensaje.properties?.headers ?? {});
    const correlationId = this.correlacionDe(mensaje);
    await context.with(padre, () =>
      runWithCorrelation(correlationId, () =>
        conSpan(
          `${mensaje.fields?.routingKey ?? colaPropia ?? 'amqp'} receive`,
          {
            kind: SpanKind.CONSUMER,
            attrs: {
              'messaging.system': 'rabbitmq',
              'messaging.destination.name': EXCHANGE,
              'messaging.rabbitmq.destination.routing_key': mensaje.fields?.routingKey,
              'messaging.message.id': mensaje.properties?.messageId,
              'messaging.message.conversation_id': correlationId,
              'evento.tipo': mensaje.properties?.type,
            },
          },
          () => this.procesar(canal, mensaje, convertir, colaPropia),
        ),
      ),
    );
  }

  /** The correlation id inside the message body (best effort: a malformed body just has none). */
  private correlacionDe(mensaje: amqp.ConsumeMessage): string {
    try {
      const crudo = JSON.parse(mensaje.content.toString('utf8')) as { correlationId?: unknown };
      return typeof crudo?.correlationId === 'string' && /^[A-Za-z0-9._-]{8,100}$/.test(crudo.correlationId) ? crudo.correlationId : 'no-correlation';
    } catch {
      return 'no-correlation';
    }
  }

  private async procesar(canal: Canal, mensaje: amqp.ConsumeMessage, convertir?: (crudo: unknown) => DomainEvent, colaPropia?: string): Promise<void> {
    // One service queue gets Booking's CloudEvents and ours: the routing key says which converter applies.
    if (colaPropia && !convertir && ENTRANTES_ROUTING_KEYS.includes(mensaje.fields?.routingKey)) convertir = bookingCloudEventToDomainEvent;
    let evento: DomainEvent;
    try {
      const crudo = JSON.parse(mensaje.content.toString('utf8')) as unknown;
      evento = convertir ? convertir(crudo) : (crudo as DomainEvent);
    } catch {
      // Not an event: it can never succeed, so it goes straight to the dead letters.
      this.contadores.muertos++;
      runtimeMetrics.recordDeadLetter();
      canal.nack(mensaje, false, false);
      await this.vigilarDlq(canal);
      return;
    }
    const { fallos } = await this.bus.despachar(evento);
    if (fallos === 0) {
      this.contadores.consumidos++;
      canal.ack(mensaje);
      return;
    }
    const intentos = Number(mensaje.properties.headers?.['x-retries'] ?? 0);
    if (intentos < MAX_REINTENTOS) {
      try {
        await this.publicar(evento, intentos + 1, colaPropia);
        this.contadores.reintentados++;
        canal.ack(mensaje);
        return;
      } catch {
        // Could not re-publish: let the broker redeliver the original.
        canal.nack(mensaje, false, true);
        return;
      }
    }
    this.contadores.muertos++;
    runtimeMetrics.recordConsumerFailure(`${evento.type}:dead_letter`);
    this.logger.error(`Event ${evento.type} (${evento.id}) failed ${MAX_REINTENTOS} times; moved to ${Q_DEAD_LETTER}`);
    runtimeMetrics.recordDeadLetter();
    canal.nack(mensaje, false, false);
    await this.vigilarDlq(canal, evento.correlationId);
  }

  /** Reads the size of the dead-letter queue (gauge `vuelos_dlq_mensajes`) and warns when it passes the threshold. Never throws. */
  private async vigilarDlq(canal: Canal, correlationId?: string): Promise<void> {
    try {
      const { messageCount } = await canal.checkQueue(Q_DEAD_LETTER);
      runtimeMetrics.setDlqMessages(messageCount);
      if (messageCount > this.umbralDlq) {
        this.logger.warn(JSON.stringify({ evento: 'dlq.alerta', cola: Q_DEAD_LETTER, mensajes: messageCount, umbral: this.umbralDlq, ...(correlationId ? { correlationId } : {}) }));
      }
    } catch {
      // Monitoring only: a failed read changes nothing about the retries.
    }
  }
}
