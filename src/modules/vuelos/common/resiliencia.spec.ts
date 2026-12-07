import { Bulkhead, BulkheadLlenoError, RegistroBulkheads, conReintento, techoEspera } from './resiliencia';

describe('conReintento', () => {
  it('grows the wait ceiling exponentially up to maxMs', () => {
    expect([1, 2, 3, 4, 5].map((n) => techoEspera(n, 100, 1000))).toEqual([100, 200, 400, 800, 1000]);
  });

  it('retries with full jitter bounded by the ceiling and gives up after N attempts', async () => {
    const esperas: number[] = [];
    let llamadas = 0;
    await expect(
      conReintento(
        async () => {
          llamadas += 1;
          throw new Error('boom');
        },
        { intentos: 4, baseMs: 100, maxMs: 250, random: () => 0.999, sleep: async (ms) => void esperas.push(ms) },
      ),
    ).rejects.toThrow('boom');
    expect(llamadas).toBe(4);
    expect(esperas).toHaveLength(3);
    expect(esperas[0]).toBeLessThan(100);
    expect(esperas[1]).toBeLessThan(200);
    expect(esperas[2]).toBeLessThan(250); // capped by maxMs
    expect(esperas[1]).toBeGreaterThan(esperas[0]);
  });

  it('jitter can be zero (random 0) and never exceeds the ceiling', async () => {
    const esperas: number[] = [];
    await conReintento(async (n) => (n < 3 ? Promise.reject(new Error('x')) : 'ok'), { intentos: 3, baseMs: 100, maxMs: 1000, random: () => 0, sleep: async (ms) => void esperas.push(ms) });
    expect(esperas).toEqual([0, 0]);
  });

  it('returns the first success and stops retrying', async () => {
    let llamadas = 0;
    const resultado = await conReintento(async (n) => (++llamadas, n === 2 ? 'ok' : Promise.reject(new Error('x'))), { intentos: 5, baseMs: 1, maxMs: 1, sleep: async () => undefined });
    expect(resultado).toBe('ok');
    expect(llamadas).toBe(2);
  });

  it('does not retry an error that is not retryable', async () => {
    let llamadas = 0;
    await expect(
      conReintento(async () => (++llamadas, Promise.reject(new Error('400'))), { intentos: 5, baseMs: 1, maxMs: 1, esReintentable: () => false, sleep: async () => undefined }),
    ).rejects.toThrow('400');
    expect(llamadas).toBe(1);
  });
});

describe('Bulkhead', () => {
  const pendiente = () => {
    let liberar!: () => void;
    const promesa = new Promise<void>((resolve) => (liberar = resolve));
    return { promesa, liberar };
  };

  it('limits concurrency, queues up to the bound and rejects beyond it', async () => {
    const bulkhead = new Bulkhead('t', 2, 1);
    const a = pendiente();
    const b = pendiente();
    const c = pendiente();
    const pa = bulkhead.ejecutar(() => a.promesa);
    const pb = bulkhead.ejecutar(() => b.promesa);
    const pc = bulkhead.ejecutar(() => c.promesa.then(() => 'c')); // queued
    expect(bulkhead.estadisticas()).toMatchObject({ activos: 2, enCola: 1 });

    await expect(bulkhead.ejecutar(async () => 'd')).rejects.toBeInstanceOf(BulkheadLlenoError);
    expect(bulkhead.estadisticas().rechazados).toBe(1);

    a.liberar();
    await pa;
    expect(bulkhead.estadisticas()).toMatchObject({ activos: 2, enCola: 0 }); // the queued one took the slot
    b.liberar();
    c.liberar();
    await pb;
    await expect(pc).resolves.toBe('c');
    expect(bulkhead.estadisticas()).toMatchObject({ activos: 0, enCola: 0, aceptados: 3 });
  });

  it('frees the slot when the work fails', async () => {
    const bulkhead = new Bulkhead('t', 1, 0);
    await expect(bulkhead.ejecutar(() => Promise.reject(new Error('x')))).rejects.toThrow('x');
    await expect(bulkhead.ejecutar(async () => 'ok')).resolves.toBe('ok');
  });

  it('the registry returns the same bulkhead per name and lists the stats', () => {
    const registro = new RegistroBulkheads();
    expect(registro.obtener('a', 1, 1)).toBe(registro.obtener('a', 9, 9));
    registro.obtener('b', 1, 1);
    expect(registro.todos().map((s) => s.nombre)).toEqual(['a', 'b']);
  });
});
