import { registrarAccion } from '../common/traza-acciones';
import { Inject, Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { AirportZones } from '../common/airport-zones';
import { toZonedBody } from '../common/zoned-time';
import { CircuitoAbiertoError, circuitos } from '../common/circuitos';
import { BulkheadLlenoError, bulkheads } from '../common/resiliencia';
import { runtimeMetrics } from '../common/runtime-metrics';
import { postJson, resolveSafeTarget, signWebhookBody, signWebhookBodyV2 } from '../common/safe-http';
import { VUELOS_CONFIG, VuelosConfig } from '../common/vuelos-config';
import { WebhookDelivery } from '../entities/webhook-delivery.entity';
import { activityGate } from '../common/activity-gate';
import { WebhookSubscription } from '../entities/webhook-subscription.entity';
import { runsDomain } from '../common/service-role';

// Every 15 s so a partner hears an event soon after it happens (the activity gate skips idle ticks, so an idle database is not woken);
// override with WEBHOOK_POLL_INTERVAL_MS (never faster than 15 s).
const POLL_INTERVAL_MS = Math.max(15_000, Number(process.env.WEBHOOK_POLL_INTERVAL_MS) || 15_000);
const BATCH = 10;
const REQUEST_TIMEOUT_MS = 5_000;
const MAX_RESPONSE_BYTES = 4_096;
/** While a delivery is being attempted it is leased this long, so another instance leaves it alone. */
const LEASE_MS = 60_000;
/** Wait before the retry after the n-th failed attempt: 1 min, 5 min, 30 min, 2 h, 6 h; then the delivery is dead. */
export const RETRY_DELAYS_MS = [60_000, 5 * 60_000, 30 * 60_000, 2 * 3_600_000, 6 * 3_600_000];

/** Per receiver host: concurrent deliveries and waiting ones (beyond that the delivery is deferred, not counted as an attempt). */
const HOST_CONCURRENCY = 2;
const HOST_QUEUE = 20;
/** Per receiver host circuit: opens after 5 failed deliveries in the rolling minute, one trial after 30 s. */
const BREAKER_VOLUME = 5;
const BREAKER_RESET_MS = 30_000;
/** A delivery held back by an open circuit or a full bulkhead is looked at again after this long. */
const DEFER_MS = 30_000;
const DEAD_CHECK_EVERY_MS = 5 * 60_000;
const DEAD_ALERT_THRESHOLD_DEFAULT = 10;

/** The receiver did not answer or answered 5xx: a failure of the destination (counts for its circuit). */
class ReceptorCaidoError extends Error {
  constructor(readonly status: number) {
    super(`the receiver answered ${status}`);
  }
}

export interface DispatchResult {
  delivered: number;
  failed: number;
  dead: number;
}

/**
 * Sends the queued webhook deliveries. Same shape as the other background jobs (timer + `running` flag + metrics):
 * it claims due rows with FOR UPDATE SKIP LOCKED and a short lease, so several instances share the work without
 * ever sending a delivery twice at the same time. Every attempt goes through the SSRF-safe client; a 2xx answer
 * delivers, anything else (or no answer) is retried with backoff until the delivery is declared dead.
 */
@Injectable()
export class WebhookDispatcherService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(WebhookDispatcherService.name);
  private timer?: NodeJS.Timeout;
  private running = false;
  private ultimaRevisionMuertas = 0;

  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
    @Inject(VUELOS_CONFIG) private readonly config: VuelosConfig,
    private readonly airportZones: AirportZones,
  ) {}

  onModuleInit(): void {
    if (!runsDomain('webhooks')) return;
    // With nobody using the system the tick is skipped, so a serverless database can sleep (common/activity-gate.ts).
    this.timer = setInterval(() => activityGate.isActive() && void this.process(), POLL_INTERVAL_MS);
    // Never keep the process (or a test run) alive just for housekeeping.
    this.timer.unref();
  }

  onModuleDestroy(): void {
    if (this.timer) clearInterval(this.timer);
  }

  async process(now: Date = new Date()): Promise<DispatchResult> {
    const result: DispatchResult = { delivered: 0, failed: 0, dead: 0 };
    if (this.running) return result;
    this.running = true;
    const startedAt = Date.now();
    try {
      // In parallel: the per-host bulkhead bounds each receiver, so a slow one does not hold up the others.
      const settled = await Promise.allSettled((await this.claimDue(now)).map((delivery) => this.attempt(delivery, now)));
      for (const s of settled) if (s.status === 'fulfilled') result[s.value] += 1;
      const failure = settled.find((s): s is PromiseRejectedResult => s.status === 'rejected');
      if (failure) throw failure.reason;
      await this.revisarMuertas(result.dead > 0);
      runtimeMetrics.recordJob('webhook-dispatcher', { durationMs: Date.now() - startedAt, result: { ...result } });
    } catch (error) {
      runtimeMetrics.recordJob('webhook-dispatcher', { durationMs: Date.now() - startedAt, error: error instanceof Error ? error.message : String(error) });
      this.logger.error(`Webhook dispatch failed: ${error instanceof Error ? error.message : String(error)}`);
    } finally {
      this.running = false;
    }
    return result;
  }

  /**
   * Counts the DEAD deliveries (gauge `vuelos_webhooks_dead`) and warns `webhook.dead.alerta` above the threshold, like the
   * dead-letter queue alert. Read when a delivery just died and otherwise at most every 5 minutes. Never throws.
   */
  private async revisarMuertas(forzar: boolean): Promise<void> {
    const ahora = Date.now();
    if (!forzar && ahora - this.ultimaRevisionMuertas < DEAD_CHECK_EVERY_MS) return;
    this.ultimaRevisionMuertas = ahora;
    try {
      const muertas = await this.dataSource.getRepository(WebhookDelivery).count({ where: { status: 'DEAD' } });
      runtimeMetrics.setWebhooksDead(muertas);
      const umbral = this.config.webhooks.deadAlertThreshold ?? DEAD_ALERT_THRESHOLD_DEFAULT;
      if (muertas > umbral) this.logger.warn(JSON.stringify({ evento: 'webhook.dead.alerta', entregasMuertas: muertas, umbral }));
    } catch {
      // The alert must never break the dispatcher.
    }
  }

  /** Due deliveries, leased to this run. */
  private async claimDue(now: Date): Promise<WebhookDelivery[]> {
    return this.dataSource.transaction(async (manager) => {
      const due = await manager
        .createQueryBuilder(WebhookDelivery, 'd')
        .where("d.status = 'PENDING' AND d.\"nextAttemptAt\" <= :now", { now })
        .orderBy('d."nextAttemptAt"', 'ASC')
        .limit(BATCH)
        .setLock('pessimistic_write')
        .setOnLocked('skip_locked')
        .getMany();
      for (const delivery of due) {
        delivery.nextAttemptAt = new Date(now.getTime() + LEASE_MS);
      }
      if (due.length > 0) await manager.save(due);
      return due;
    });
  }

  private async attempt(delivery: WebhookDelivery, now: Date): Promise<keyof DispatchResult> {
    const repo = this.dataSource.getRepository(WebhookDelivery);
    const subscription = await this.dataSource.getRepository(WebhookSubscription).findOne({ where: { id: delivery.subscriptionId } });
    if (!subscription || !subscription.active) {
      await repo.update({ deliveryId: delivery.deliveryId }, { status: 'DEAD', lastError: 'subscription removed' });
      return 'dead';
    }

    delivery.attempts += 1;
    let statusCode: number | null = null;
    let error: string | null = null;
    try {
      // Resolved again at every attempt: an address that turned private since registration is refused.
      const target = await resolveSafeTarget(subscription.url, this.config.webhooks.allowPrivateHosts);
      const destino = `webhook:${target.url.host}`;
      const timestamp = String(Math.floor(now.getTime() / 1000));
      // Contract v2 subscribers get a structured CloudEvent signed over the body; v1.5 ones keep `timestamp.body`.
      const v2 = subscription.apiVersion === 2;
      // v2 instants go out with their real offset (the stored payload stays in UTC); converted BEFORE signing, the HMAC covers what is sent.
      const body = JSON.stringify(v2 ? await toZonedBody(delivery.payload, this.airportZones) : delivery.payload);
      const headers = {
        'User-Agent': 'RAM-Alliance-Webhooks/1',
        'X-Webhook-Id': delivery.deliveryId,
        'X-Webhook-Event': delivery.eventType,
        'X-Webhook-Timestamp': timestamp,
        'X-Webhook-Signature': v2 ? signWebhookBodyV2(subscription.secret, body) : signWebhookBody(subscription.secret, timestamp, body),
        ...(v2 ? { 'Content-Type': 'application/cloudevents+json', 'X-Correlation-Id': String((delivery.payload as { correlationid?: string }).correlationid ?? '') } : {}),
      };
      // Per host: a bulkhead (a slow subscriber holds only its own slots) and a circuit (a dead one is not called again for a while).
      const response = await bulkheads.obtener(destino, HOST_CONCURRENCY, HOST_QUEUE).ejecutar(() =>
        circuitos.ejecutar(
          destino,
          async () => {
            const answer = await postJson(target, body, headers, { timeoutMs: REQUEST_TIMEOUT_MS, maxResponseBytes: MAX_RESPONSE_BYTES, destino: 'webhooks' });
            // Only a failure of the receiver (no answer, 5xx) counts for the circuit; a 4xx is its business answer.
            if (answer.status >= 500 || answer.status === 0) throw new ReceptorCaidoError(answer.status);
            return answer;
          },
          { opciones: { volumen: BREAKER_VOLUME, resetMs: BREAKER_RESET_MS } },
        ),
      );
      statusCode = response.status;
      if (response.status < 200 || response.status >= 300) error = `the receiver answered ${response.status}`;
    } catch (e) {
      if (e instanceof CircuitoAbiertoError || e instanceof BulkheadLlenoError) {
        // Nothing was sent: the attempt does not count against the retry schedule; look again soon.
        delivery.attempts -= 1;
        await repo.update({ deliveryId: delivery.deliveryId }, { lastError: e.message.slice(0, 300), nextAttemptAt: new Date(now.getTime() + DEFER_MS) });
        return 'failed';
      }
      if (e instanceof ReceptorCaidoError) statusCode = e.status || null;
      error = e instanceof Error ? e.message : String(e);
    }

    if (!error) {
      await repo.update({ deliveryId: delivery.deliveryId }, { status: 'DELIVERED', attempts: delivery.attempts, lastStatusCode: statusCode, lastError: null, deliveredAt: new Date() });
      this.traza(delivery, 'OK', `http=${statusCode}`);
      return 'delivered';
    }

    const retryIn = RETRY_DELAYS_MS[delivery.attempts - 1];
    if (retryIn === undefined) {
      await repo.update({ deliveryId: delivery.deliveryId }, { status: 'DEAD', attempts: delivery.attempts, lastStatusCode: statusCode, lastError: error.slice(0, 300) });
      this.traza(delivery, 'ERROR', `http=${statusCode ?? 'sin-respuesta'} agotado`);
      return 'dead';
    }
    await repo.update(
      { deliveryId: delivery.deliveryId },
      { attempts: delivery.attempts, lastStatusCode: statusCode, lastError: error.slice(0, 300), nextAttemptAt: new Date(now.getTime() + retryIn) },
    );
    return 'failed';
  }

  /** One row in the trail for the outcome of a delivery (not for each retry): the webhook is how a partner hears about us. */
  private traza(delivery: WebhookDelivery, estado: 'OK' | 'ERROR', resumen: string): void {
    const correlationId = (delivery.payload as { correlationid?: unknown } | null)?.correlationid;
    registrarAccion({ tipo: 'llamada.webhook', agregadoId: delivery.eventId, resumen: `${delivery.eventType} ${resumen}`, estado, ...(typeof correlationId === 'string' && correlationId ? { correlationId } : {}) });
  }
}
