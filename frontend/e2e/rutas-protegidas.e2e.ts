import { expect, test } from '@playwright/test';
import { mockApi } from './support/api';

test.describe('Rutas protegidas (routes/guards.tsx)', () => {
  test('/admin sin sesión redirige al login y recuerda a dónde iba', async ({ page }) => {
    await mockApi(page);

    await page.goto('/admin');

    await expect(page).toHaveURL(/\/login\?next=%2Fadmin(%2Fdashboard)?$/);
    await expect(page.getByRole('heading', { level: 1, name: 'Iniciar sesión' })).toBeVisible();
    await expect(page.getByRole('heading', { name: 'Esta sección es solo para administradores' })).toHaveCount(0);
  });

  test('/mis-ordenes sin sesión de cliente también pide iniciar sesión', async ({ page }) => {
    await mockApi(page);

    await page.goto('/mis-ordenes');

    await expect(page).toHaveURL(/\/login\?next=%2Fmis-ordenes$/);
    await expect(page.getByRole('heading', { level: 1, name: 'Iniciar sesión' })).toBeVisible();
  });
});
