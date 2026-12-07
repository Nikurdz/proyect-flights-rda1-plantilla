import { ConfigService } from '@nestjs/config';
import { CaosInyectadoError, caosActivoPara, configurarCaos, fallaAlAzar, inyectarCaos } from './caos';
import { loadVuelosConfig } from './vuelos-config';

const cfg = (extra: Partial<{ enabled: boolean; failRate: number; latencyMs: number; targets: string[] }> = {}) => ({ enabled: true, failRate: 1, latencyMs: 0, targets: ['booking-stock'], ...extra });

describe('inyectarCaos', () => {
  afterEach(() => configurarCaos(undefined));

  it('is a no-op by default and when disabled', async () => {
    configurarCaos(undefined);
    await expect(inyectarCaos('booking-stock')).resolves.toBeUndefined();
    configurarCaos(cfg({ enabled: false }));
    await expect(inyectarCaos('booking-stock')).resolves.toBeUndefined();
  });

  it('only touches the listed targets (or * for all)', async () => {
    configurarCaos(cfg());
    await expect(inyectarCaos('webhooks')).resolves.toBeUndefined();
    await expect(inyectarCaos('booking-stock')).rejects.toBeInstanceOf(CaosInyectadoError);
    configurarCaos(cfg({ targets: ['*'] }));
    expect(caosActivoPara('estado-vuelo')).toBe(true);
  });

  it('fails with probability failRate and waits the latency first', async () => {
    const esperas: number[] = [];
    let r = 0.2;
    configurarCaos(cfg({ failRate: 0.5, latencyMs: 300 }), { random: () => r, sleep: async (ms) => void esperas.push(ms) });
    await expect(inyectarCaos('booking-stock')).rejects.toBeInstanceOf(CaosInyectadoError);
    r = 0.9;
    await expect(inyectarCaos('booking-stock')).resolves.toBeUndefined();
    expect(esperas).toEqual([300, 300]);
  });

  it('fallaAlAzar follows the rate and is false when disabled', () => {
    configurarCaos(cfg({ failRate: 0.4 }), { random: () => 0.1 });
    expect(fallaAlAzar()).toBe(true);
    configurarCaos(cfg({ failRate: 0.4, enabled: false }), { random: () => 0.1 });
    expect(fallaAlAzar()).toBe(false);
  });
});

describe('loadVuelosConfig chaos', () => {
  const config = (extra: Record<string, string>) => new ConfigService({ JWT_SECRET: 'x'.repeat(40), ...extra });

  it('is off by default with sane defaults', () => {
    expect(loadVuelosConfig(config({})).chaos).toEqual({ enabled: false, failRate: 0.3, latencyMs: 0, targets: ['booking-stock', 'webhooks', 'estado-vuelo'] });
  });

  it('parses a valid configuration', () => {
    const { chaos } = loadVuelosConfig(config({ CHAOS_ENABLED: 'true', CHAOS_FAIL_RATE: '0.4', CHAOS_LATENCY_MS: '250', CHAOS_TARGETS: 'booking-stock, webhooks' }));
    expect(chaos).toEqual({ enabled: true, failRate: 0.4, latencyMs: 250, targets: ['booking-stock', 'webhooks'] });
  });

  it('is refused in production, like WEBHOOKS_ALLOW_PRIVATE_HOSTS', () => {
    // ConfigService reads process.env first (NODE_ENV=test under jest), so the production environment is a plain stub.
    const prod = (extra: Record<string, string>) => {
      const values: Record<string, string> = { NODE_ENV: 'production', JWT_SECRET: 'x'.repeat(40), DATA_ENCRYPTION_KEY: Buffer.alloc(32, 1).toString('base64'), ...extra };
      return { get: (key: string, fallback?: string) => values[key] ?? fallback } as unknown as ConfigService;
    };
    expect(() => loadVuelosConfig(prod({ CHAOS_ENABLED: 'true' }))).toThrow(/CHAOS_ENABLED=true is not allowed in production/);
    expect(() => loadVuelosConfig(prod({}))).not.toThrow();
  });

  it('rejects out-of-range values', () => {
    expect(() => loadVuelosConfig(config({ CHAOS_FAIL_RATE: '1.5' }))).toThrow(/CHAOS_FAIL_RATE/);
    expect(() => loadVuelosConfig(config({ CHAOS_LATENCY_MS: '-1' }))).toThrow(/CHAOS_LATENCY_MS/);
    expect(() => loadVuelosConfig(config({ CHAOS_TARGETS: 'ok,bad target!' }))).toThrow(/CHAOS_TARGETS/);
  });
});
