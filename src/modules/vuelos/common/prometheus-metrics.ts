import { Counter, Gauge, Registry, collectDefaultMetrics } from 'prom-client';
import { circuitos } from './circuitos';
import { RuntimeMetrics, runtimeMetrics } from './runtime-metrics';

/**
 * Prometheus exposition of the process-local counters (`runtime-metrics.ts`) plus the Node defaults. Own registry (never the
 * global one), values read at scrape time. Like the counters, they restart from zero with the process: Prometheus handles that
 * for counters (`rate()`/`increase()`). Labels are bounded sets (HTTP statuses, problem codes, event types, job names).
 */
export function crearRegistroPrometheus(metrics: RuntimeMetrics = runtimeMetrics, conDefecto = true): Registry {
  const registry = new Registry();
  if (conDefecto) collectDefaultMetrics({ register: registry });

  const contador = (name: string, help: string, labelNames: string[], valores: () => Array<[Record<string, string>, number]>) =>
    new Counter({
      name,
      help,
      labelNames,
      registers: [registry],
      collect() {
        this.reset();
        for (const [labels, value] of valores()) this.inc(labels, value);
      },
    });
  const porClave = (label: string, mapa: () => Map<string, number>) => () => [...mapa().entries()].map(([k, v]): [Record<string, string>, number] => [{ [label]: k }, v]);

  contador('vuelos_http_requests_total', 'Peticiones HTTP atendidas, por estado.', ['status'], porClave('status', () => metrics.counters().statuses));
  contador('vuelos_errors_total', 'Respuestas de error por código de problema.', ['code'], porClave('code', () => metrics.counters().problemCodes));
  contador('vuelos_events_published_total', 'Eventos de dominio publicados, por tipo.', ['type'], porClave('type', () => metrics.counters().events));
  contador('vuelos_event_consumer_failures_total', 'Fallos de consumidores de eventos, por tipo.', ['type'], porClave('type', () => metrics.counters().consumerFailures));
  contador('vuelos_rate_limited_total', 'Peticiones rechazadas por límite de tasa.', [], () => [[{}, metrics.counters().rateLimited]]);
  contador('vuelos_dlq_failures_total', 'Mensajes enviados a la cola de mensajes muertos (q.dead_letter).', [], () => [[{}, metrics.counters().deadLetters]]);
  contador('vuelos_job_runs_total', 'Ejecuciones de tareas periódicas.', ['job'], () => [...metrics.counters().jobs.entries()].map(([job, s]): [Record<string, string>, number] => [{ job }, s.runs]));
  contador('vuelos_job_failures_total', 'Ejecuciones fallidas de tareas periódicas.', ['job'], () => [...metrics.counters().jobs.entries()].map(([job, s]): [Record<string, string>, number] => [{ job }, s.failures]));

  new Gauge({
    name: 'vuelos_job_last_run_timestamp_seconds',
    help: 'Instante (epoch, s) de la última ejecución de cada tarea periódica.',
    labelNames: ['job'],
    registers: [registry],
    collect() {
      this.reset();
      for (const [job, s] of metrics.counters().jobs) if (s.lastRunAt) this.set({ job }, Date.parse(s.lastRunAt) / 1000);
    },
  });
  new Gauge({
    name: 'vuelos_job_last_duration_seconds',
    help: 'Duración (s) de la última ejecución de cada tarea periódica.',
    labelNames: ['job'],
    registers: [registry],
    collect() {
      this.reset();
      for (const [job, s] of metrics.counters().jobs) if (s.lastDurationMs !== null) this.set({ job }, s.lastDurationMs / 1000);
    },
  });
  new Gauge({
    name: 'vuelos_dlq_mensajes',
    help: 'Mensajes en la cola q.dead_letter según la última lectura del broker.',
    registers: [registry],
    collect() {
      const n = metrics.counters().dlqMessages;
      if (n !== null) this.set(n);
    },
  });
  new Gauge({
    name: 'vuelos_webhooks_dead',
    help: 'Entregas de webhooks en estado DEAD según el último conteo del despachador.',
    registers: [registry],
    collect() {
      const n = metrics.counters().webhooksDead;
      if (n !== null) this.set(n);
    },
  });
  new Gauge({
    name: 'vuelos_circuito_estado',
    help: 'Estado de cada circuit breaker de salida: 0 cerrado, 1 semiabierto, 2 abierto.',
    labelNames: ['destino'],
    registers: [registry],
    collect() {
      this.reset();
      for (const { destino, estado } of circuitos.todos()) this.set({ destino }, estado === 'CERRADO' ? 0 : estado === 'SEMIABIERTO' ? 1 : 2);
    },
  });
  return registry;
}
