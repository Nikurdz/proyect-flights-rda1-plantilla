import { randomUUID } from 'node:crypto';
import { Injectable, Logger } from '@nestjs/common';
import { Actor, currentActor, currentCorrelationId } from './correlation';
import { activityGate } from './activity-gate';
import { eventSchemaMode, eventSchemas } from './event-schemas';
import { runtimeMetrics } from './runtime-metrics';
import { SpanKind } from '@opentelemetry/api';
import { conSpan, poner } from './tracing';

// SRS §10.3: every event carries id, type, schema version, instant, market, correlation id
// and the affected aggregate. Consumers must be idempotent (events may be delivered twice).
export interface DomainEvent<T = unknown> {
  id: string;
  type: string;
  schemaVersion: number;
  occurredAt: string;
  market: string | null;
  correlationId: string;
  aggregateId: string;
  payload: T;
  /** Who caused it (the verified account of the request); absent for jobs and consumers. */
  actor?: Actor;
}

export type DomainEventHandler = (event: DomainEvent) => Promise<void> | void;

/** A message broker the bus can hand events to. While one is set, consumers run when the broker delivers (at least once). */
export interface EventTransport {
  /** Hands the event to the broker. Throws if it cannot (the bus then delivers locally, so no event is lost). */
  publicar(event: DomainEvent): Promise<void>;
}

/**
 * In-process event bus. There is no message broker in this phase (RDA1), so domains in
 * the same deployable integrate through this instead of calling each other directly; a
 * broker adapter can replace publish() later without touching producers or consumers.
 * A failing consumer is logged and isolated — it can never fail the producer's request.
 */
@Injectable()
export class DomainEventBus {
  private readonly logger = new Logger('DomainEvents');
  private readonly handlers = new Map<string, DomainEventHandler[]>();
  private readonly catchAll: DomainEventHandler[] = [];
  private transport: EventTransport | null = null;

  subscribe(type: string, handler: DomainEventHandler): void {
    const list = this.handlers.get(type) ?? [];
    list.push(handler);
    this.handlers.set(type, list);
  }

  /** Routes events through a broker (RabbitMQ) instead of calling the consumers directly. `null` goes back to in-process. */
  setTransport(transport: EventTransport | null): void {
    this.transport = transport;
  }

  /** A consumer of every event, whatever its type (the audit trail). */
  subscribeAll(handler: DomainEventHandler): void {
    this.catchAll.push(handler);
  }

  async publish<T>(
    type: string,
    aggregateId: string,
    payload: T,
    options: { market?: string | null } = {},
  ): Promise<DomainEvent<T>> {
    // The payload must honour the event's JSON Schema (contracts/eventos). A type without a schema is announced, not blocked.
    const validation = eventSchemas().validar(type, payload);
    if (!validation.ok) this.rechazarPayload(type, validation.errors);
    const event: DomainEvent<T> = {
      id: randomUUID(),
      type,
      schemaVersion: validation.major ?? 1,
      occurredAt: new Date().toISOString(),
      market: options.market ?? null,
      correlationId: currentCorrelationId(),
      aggregateId,
      payload,
      ...(currentActor() ? { actor: currentActor()! } : {}),
    };

    this.logger.log(`${type} aggregate=${aggregateId} [${event.correlationId}]`);
    runtimeMetrics.recordEvent(type);
    activityGate.touch();
    // PRODUCER span: the transport injects its context as `traceparent` in the AMQP headers (ids and codes only, no payload).
    await conSpan(
      `${type} publish`,
      {
        kind: SpanKind.PRODUCER,
        attrs: {
          'messaging.system': 'rabbitmq',
          'messaging.destination.name': 'booking.events',
          'messaging.message.id': event.id,
          'messaging.message.conversation_id': event.correlationId,
          'evento.tipo': type,
        },
      },
      async (span) => {
        if (this.transport) {
          try {
            await this.transport.publicar(event);
            poner({ 'evento.entrega': 'broker' }, span);
            return;
          } catch (error) {
            this.logger.error(`Broker unavailable for ${type} (event ${event.id}), delivering in process: ${error instanceof Error ? error.message : String(error)}`);
          }
        }
        poner({ 'evento.entrega': 'en_proceso' }, span);
        await this.despachar(event);
      },
    );
    return event;
  }

  /**
   * Runs the consumers of an event, one after another. A consumer that throws is logged and does not stop the rest;
   * the number of failures is returned so a broker consumer can retry the message (consumers are idempotent).
   */
  async despachar(event: DomainEvent): Promise<{ fallos: number }> {
    const inicio = Date.now();
    const recibidoEn = new Date().toISOString();
    let fallos = 0;
    // A message from the broker may come from another producer: an invalid payload is not handed to the consumers, it
    // counts as a failure so the broker retries it and finally dead-letters it (strict mode only).
    const validation = eventSchemas().validar(event.type, event.payload);
    if (!validation.ok) {
      this.logger.error(`Event ${event.type} (${event.id}) does not match its schema v${validation.major}: ${validation.errors}`);
      if (eventSchemaMode() === 'strict') {
        runtimeMetrics.recordConsumerFailure(event.type);
        return { fallos: 1 };
      }
    }
    for (const handler of [...(this.handlers.get(event.type) ?? []), ...this.catchAll]) {
      try {
        await handler(event);
      } catch (error) {
        fallos++;
        runtimeMetrics.recordConsumerFailure(event.type);
        this.logger.error(`Consumer of ${event.type} failed (event ${event.id}): ${error instanceof Error ? error.message : String(error)}`);
      }
    }
    this.logger.log(
      JSON.stringify({ event_received: event.type, event_id: event.id, correlation_id: event.correlationId, emitted_at: event.occurredAt, received_at: recibidoEn, status: fallos ? 'PARTIAL_FAILURE' : 'OK', duration_ms: Date.now() - inicio }),
    );
    return { fallos };
  }

  private rechazarPayload(type: string, errors: string): void {
    const mode = eventSchemaMode();
    if (mode === 'off') return;
    const message = `Payload of ${type} does not match its schema: ${errors}`;
    if (mode === 'strict') throw new Error(message);
    this.logger.error(message);
  }
}
