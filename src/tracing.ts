/**
 * OpenTelemetry bootstrap. It must be the FIRST import of main.ts, so the instrumentations patch http/express/pg/amqplib
 * before Nest (or the drivers) load them.
 *
 * Tracing is OFF unless OTEL_EXPORTER_OTLP_ENDPOINT is set: nothing below is even required (the SDK packages are loaded
 * lazily), so there is no overhead and no warning. The service is `vuelos-api` (OTEL_SERVICE_NAME overrides). Spans go to
 * an OTLP/HTTP collector (Jaeger all-in-one in the `observabilidad` compose profile). An incoming W3C `traceparent`
 * header makes the client request the parent of the server span.
 */
if (process.env.OTEL_EXPORTER_OTLP_ENDPOINT?.trim() && process.env.OTEL_SDK_DISABLED !== 'true') {
  /* eslint-disable @typescript-eslint/no-require-imports */
  process.env.OTEL_SERVICE_NAME ||= 'vuelos-api';
  try {
    const { NodeSDK } = require('@opentelemetry/sdk-node');
    const { OTLPTraceExporter } = require('@opentelemetry/exporter-trace-otlp-http');
    const { HttpInstrumentation } = require('@opentelemetry/instrumentation-http');
    const { ExpressInstrumentation } = require('@opentelemetry/instrumentation-express');
    const { NestInstrumentation } = require('@opentelemetry/instrumentation-nestjs-core');
    const { PgInstrumentation } = require('@opentelemetry/instrumentation-pg');
    const { AmqplibInstrumentation } = require('@opentelemetry/instrumentation-amqplib');

    // Health probes are noise (and must not count as use of the system either).
    const esSonda = (url?: string): boolean => /^\/api\/v\d+\/health/.test(url ?? '');

    const sdk = new NodeSDK({
      // OTLP/HTTP; the endpoint and headers come from the standard OTEL_EXPORTER_OTLP_* variables (/v1/traces is appended).
      traceExporter: new OTLPTraceExporter(),
      instrumentations: [
        new HttpInstrumentation({ ignoreIncomingRequestHook: (req: { url?: string }) => esSonda(req.url) }),
        new ExpressInstrumentation(),
        new NestInstrumentation(),
        new PgInstrumentation(),
        new AmqplibInstrumentation(),
      ],
    });
    sdk.start();
    const apagar = (): void => {
      void (sdk.shutdown() as Promise<void>).catch(() => undefined);
    };
    process.once('SIGTERM', apagar);
    process.once('beforeExit', apagar);
  } catch (error) {
    // Observability must never stop the API from starting.
    console.warn(`OpenTelemetry could not start, tracing stays off: ${error instanceof Error ? error.message : String(error)}`);
  }
}

export {};
