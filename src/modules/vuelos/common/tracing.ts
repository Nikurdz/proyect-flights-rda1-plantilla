import { Span, SpanKind, SpanStatusCode, trace } from '@opentelemetry/api';

/**
 * Manual spans (the purchase saga, the event bus). Without the SDK (OTEL_EXPORTER_OTLP_ENDPOINT unset) `@opentelemetry/api`
 * hands out no-op spans, so everything here costs nothing and changes no behaviour.
 *
 * Attributes go through a white list: only ids, codes, counts and minor units. Names, documents, e-mails, payment tokens
 * and contact data are encrypted at rest and must never reach a trace backend.
 */
export type AtributoSpan = string | number | boolean;
export type Atributos = Record<string, AtributoSpan | undefined | null>;

const tracer = trace.getTracer('vuelos-api');

/** Keys that may be emitted. A key outside this list is dropped silently. */
const CLAVES_PERMITIDAS = /^(app\.(correlation_id|actor\.tipo)|compra\.[a-z_.]+|pago\.(id|estado|metodo|cuotas|pasarela|rechazo\.codigo)|emision\.(tiene_factura|billetes)|evento\.(tipo|entrega)|error\.code|messaging\.[a-z_.]+|db\.system)$/;
const EMAIL = /[^\s@]+@[^\s@]+\.[^\s@]+/;

/** Keeps the allowed keys with primitive values; a value that looks like an e-mail is dropped too. */
export function atributosSeguros(attrs: Atributos | undefined): Record<string, AtributoSpan> {
  const salida: Record<string, AtributoSpan> = {};
  for (const [clave, valor] of Object.entries(attrs ?? {})) {
    if (valor === undefined || valor === null || !CLAVES_PERMITIDAS.test(clave)) continue;
    if (typeof valor === 'string' && EMAIL.test(valor)) continue;
    salida[clave] = valor;
  }
  return salida;
}

/** Sets allowed attributes on a span (the active one when none is given). */
export function poner(attrs: Atributos, span: Span | undefined = trace.getActiveSpan()): void {
  if (span) span.setAttributes(atributosSeguros(attrs));
}

/** Runs `fn` inside a new active span; an exception is recorded on it and rethrown. */
export function conSpan<T>(nombre: string, opts: { kind?: SpanKind; attrs?: Atributos }, fn: (span: Span) => Promise<T> | T): Promise<T> {
  return tracer.startActiveSpan(nombre, { kind: opts.kind ?? SpanKind.INTERNAL, attributes: atributosSeguros(opts.attrs) }, async (span) => {
    try {
      return await fn(span);
    } catch (error) {
      span.recordException(error instanceof Error ? error : new Error(String(error)));
      span.setStatus({ code: SpanStatusCode.ERROR });
      throw error;
    } finally {
      span.end();
    }
  });
}

/** `trace_id` / `span_id` of the active span, for the log lines; empty when there is none. */
export function contextoDeTraza(): { trace_id?: string; span_id?: string } {
  const ctx = trace.getActiveSpan()?.spanContext();
  return ctx && ctx.traceId !== '00000000000000000000000000000000' ? { trace_id: ctx.traceId, span_id: ctx.spanId } : {};
}
