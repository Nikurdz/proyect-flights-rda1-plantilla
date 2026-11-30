import * as express from 'express';
import helmet from 'helmet';
import * as request from 'supertest';
import { helmetOptions, swaggerPublico } from './seguridad-http';

describe('seguridad-http', () => {
  it('sends security headers without a CSP and lets other origins read the answers', async () => {
    const app = express();
    app.use(helmet(helmetOptions()));
    app.get('/x', (_req, res) => res.json({ ok: true }));
    const res = await request(app).get('/x').expect(200);
    expect(res.headers['x-content-type-options']).toBe('nosniff');
    expect(res.headers['content-security-policy']).toBeUndefined();
    expect(res.headers['cross-origin-resource-policy']).toBe('cross-origin');
    expect(res.headers['cross-origin-embedder-policy']).toBeUndefined();
    expect(res.headers['x-powered-by']).toBeUndefined();
  });

  it('exposes /api/docs outside production or with SWAGGER_PUBLIC=true only', () => {
    expect(swaggerPublico({ NODE_ENV: 'development' })).toBe(true);
    expect(swaggerPublico({})).toBe(true);
    expect(swaggerPublico({ NODE_ENV: 'production' })).toBe(false);
    expect(swaggerPublico({ NODE_ENV: 'production', SWAGGER_PUBLIC: 'false' })).toBe(false);
    expect(swaggerPublico({ NODE_ENV: 'production', SWAGGER_PUBLIC: 'true' })).toBe(true);
  });
});
