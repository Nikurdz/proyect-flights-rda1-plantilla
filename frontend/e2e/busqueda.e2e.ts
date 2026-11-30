import { expect, test } from '@playwright/test';
import { mockApi } from './support/api';

test.describe('Búsqueda de vuelos', () => {
  test('desde la home: elegir ruta, buscar y ver los vuelos con hora de Ecuador', async ({ page }) => {
    const calls = await mockApi(page);

    await page.goto('/');
    await expect(page.getByRole('heading', { level: 1, name: '¿A dónde viajas?' })).toBeVisible();

    await page.getByRole('button', { name: 'Quito a Guayaquil' }).click();
    await page.getByRole('button', { name: 'Solo ida' }).click();
    await page.getByRole('button', { name: 'Buscar vuelos' }).click();

    await expect(page).toHaveURL(/\/resultados\?.*origin=UIO.*destination=GYE/);
    await expect(page.getByRole('heading', { level: 1, name: 'Quito a Guayaquil' })).toBeVisible();

    // 14:30 UTC = 09:30 en Ecuador, aunque el navegador esté en UTC.
    await expect(page.getByRole('button', { name: 'Elegir vuelo RA100, 09:30' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Elegir vuelo RA102, 14:00' })).toBeVisible();
    await expect(page.getByText('$86.00').first()).toBeVisible();

    expect(calls.log).toContain('GET /disponibilidad');
  });
});
