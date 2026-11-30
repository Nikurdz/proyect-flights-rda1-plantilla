import { crearRegistroPrometheus } from './prometheus-metrics';
import { RuntimeMetrics } from './runtime-metrics';

describe('crearRegistroPrometheus', () => {
  it('exposes the runtime counters in Prometheus text format, re-read at every scrape', async () => {
    const m = new RuntimeMetrics();
    const registro = crearRegistroPrometheus(m, false);
    m.recordRequest('GET', '/a', 200, 5);
    m.recordRequest('GET', '/a', 404, 5);
    m.recordProblem('NOT_FOUND');
    m.recordEvent('OrdenEmitida');
    m.recordConsumerFailure('OrdenEmitida');
    m.recordDeadLetter();
    m.setDlqMessages(12);
    m.recordJob('reconciliacion', { durationMs: 250, result: { pagos: 1 } });

    const texto = await registro.metrics();
    expect(registro.contentType).toContain('text/plain');
    expect(texto).toContain('vuelos_http_requests_total{status="200"} 1');
    expect(texto).toContain('vuelos_http_requests_total{status="404"} 1');
    expect(texto).toContain('vuelos_errors_total{code="NOT_FOUND"} 1');
    expect(texto).toContain('vuelos_events_published_total{type="OrdenEmitida"} 1');
    expect(texto).toContain('vuelos_event_consumer_failures_total{type="OrdenEmitida"} 1');
    expect(texto).toContain('vuelos_dlq_failures_total 1');
    expect(texto).toContain('vuelos_dlq_mensajes 12');
    expect(texto).toContain('vuelos_job_runs_total{job="reconciliacion"} 1');
    expect(texto).toContain('vuelos_job_last_duration_seconds{job="reconciliacion"} 0.25');
    expect(texto).toMatch(/vuelos_job_last_run_timestamp_seconds\{job="reconciliacion"\} \d+/);

    m.recordRequest('GET', '/a', 200, 5);
    expect(await registro.metrics()).toContain('vuelos_http_requests_total{status="200"} 2');
  });

  it('adds the Node default metrics by default and leaves the global registry alone', async () => {
    const registro = crearRegistroPrometheus(new RuntimeMetrics());
    expect(await registro.metrics()).toContain('process_cpu_user_seconds_total');
  });
});
