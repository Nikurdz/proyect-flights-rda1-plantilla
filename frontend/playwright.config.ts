import { defineConfig, devices } from '@playwright/test';

const PORT = 4173;
const CI = Boolean(process.env.CI);

/**
 * Pruebas E2E de navegador, sin backend: cada prueba simula `/api/v1/**` con `page.route` (e2e/support/api.ts).
 * El servidor es el build de producción servido con `vite preview` (más estable que el modo dev, que
 * re-optimiza dependencias y recarga la página a mitad de una prueba). Se compila a `dist-e2e` para no tocar `dist`.
 */
export default defineConfig({
  testDir: './e2e',
  testMatch: '**/*.e2e.ts', // no `.test`/`.spec`: así Vitest nunca las recoge
  fullyParallel: true,
  forbidOnly: CI,
  retries: CI ? 1 : 0,
  workers: CI ? 2 : undefined,
  timeout: 30_000,
  expect: { timeout: 7_000 },
  reporter: [['list'], ['html', { outputFolder: 'playwright-report', open: 'never' }]],
  outputDir: 'test-results',
  use: {
    baseURL: `http://localhost:${PORT}`,
    locale: 'es-EC',
    // El navegador NO está en hora de Ecuador a propósito: la app debe mostrar siempre hora de Ecuador (UTC-5).
    timezoneId: 'UTC',
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
  webServer: {
    command: `npx vite build --outDir dist-e2e --emptyOutDir && npx vite preview --outDir dist-e2e --port ${PORT} --strictPort`,
    url: `http://localhost:${PORT}`,
    reuseExistingServer: !CI,
    timeout: 240_000,
    env: { VITE_API_URL: '/api/v1', VITE_SHOW_TEST_CARDS: 'false' },
  },
});
