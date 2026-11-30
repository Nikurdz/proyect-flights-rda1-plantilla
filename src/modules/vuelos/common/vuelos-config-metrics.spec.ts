import { ConfigService } from '@nestjs/config';
import { loadVuelosConfig } from './vuelos-config';

const config = (extra: Record<string, string>) => new ConfigService({ JWT_SECRET: 'x'.repeat(40), ...extra });

describe('loadVuelosConfig METRICS_TOKEN', () => {
  it('is optional', () => {
    expect(() => loadVuelosConfig(config({}))).not.toThrow();
  });
  it('needs at least 24 characters when set', () => {
    expect(() => loadVuelosConfig(config({ METRICS_TOKEN: 'corto' }))).toThrow(/METRICS_TOKEN/);
    expect(() => loadVuelosConfig(config({ METRICS_TOKEN: 'm'.repeat(24) }))).not.toThrow();
  });
});
