import { expect, test } from '@playwright/test';
import { mockApi } from './support/api';

// Un adulto, vuelo nacional (UIO a GYE): el vencimiento del documento es opcional.
// 1712345675 es una cédula ecuatoriana con dígito verificador correcto (lib/passenger-rules.ts).
const PASAJERO = {
  nombres: 'Ana María',
  apellidos: 'Pérez Gómez',
  nacimiento: '1990-05-15',
  cedula: '1712345675',
  correo: 'ana.perez@example.com',
  telefono: '+593 99 123 4567',
};

const OFERTA = '33333333-3333-4333-8333-333333333333';

test.describe('Compra como invitado', () => {
  test('de la búsqueda a la confirmación con el código de reserva', async ({ page }) => {
    const calls = await mockApi(page);

    // 1. Resultados (se entra por la URL que arma el buscador) y selección de vuelo y tarifa.
    await page.goto('/resultados?origin=UIO&destination=GYE&outbound=2030-06-15&trip=OW&adt=1&cabin=ECONOMY&sort=RECOMENDADO');
    await page.getByRole('button', { name: 'Elegir vuelo RA100, 09:30' }).click();

    const tarifas = page.getByRole('dialog');
    await expect(tarifas.getByRole('button', { name: 'Elegir tarifa Basic' })).toBeVisible();
    await expect(tarifas.getByRole('button', { name: 'Elegir tarifa Light' })).toBeVisible();
    await tarifas.getByRole('button', { name: 'Elegir tarifa Basic' }).click();

    // 2. La compra abre una sesión de invitado y arma la oferta.
    await expect(page).toHaveURL(new RegExp(`/checkout/${OFERTA}$`));
    await expect(page.getByRole('heading', { level: 1, name: 'Pasajeros y contacto' })).toBeVisible();
    expect(calls.log).toEqual(expect.arrayContaining(['POST /auth/invitado', 'POST /ofertas']));

    // 3. Pasajeros y contacto.
    await page.getByLabel('Nombres').fill(PASAJERO.nombres);
    await page.getByLabel('Apellidos').fill(PASAJERO.apellidos);
    await page.getByLabel('Fecha de nacimiento').fill(PASAJERO.nacimiento);
    await page.getByLabel('Número de documento').fill(PASAJERO.cedula);
    await page.getByLabel('Correo electrónico').fill(PASAJERO.correo);
    await page.getByLabel('Teléfono').fill(PASAJERO.telefono);
    await page.getByRole('button', { name: 'Continuar a facturación' }).click();

    // 4. Facturación: se copian los datos del pasajero 1.
    await expect(page.getByRole('heading', { level: 1, name: 'Datos de facturación' })).toBeVisible();
    await page.getByRole('button', { name: 'Usar datos del pasajero 1' }).click();
    await page.getByLabel('Dirección').fill('Av. Amazonas N23-45 y Wilson');
    await page.getByRole('button', { name: 'Continuar a condiciones' }).click();

    // 5. Condiciones: el botón sigue desactivado hasta marcar las tres casillas.
    await expect(page.getByRole('heading', { level: 1, name: 'Condiciones del viaje' })).toBeVisible();
    const continuar = page.getByRole('button', { name: 'Continuar al pago' });
    await expect(continuar).toBeDisabled();
    await page.getByRole('checkbox', { name: 'Acepto los términos y condiciones generales' }).check();
    await page.getByRole('checkbox', { name: 'Acepto las condiciones del contrato de transporte aéreo' }).check();
    await page.getByRole('checkbox', { name: 'Confirmo que mis datos son verídicos' }).check();
    await expect(continuar).toBeEnabled();
    await continuar.click();

    // 6. Pago simulado: cualquier tarjeta válida se aprueba y no se envía el número.
    await expect(page.getByRole('heading', { level: 1, name: 'Pago' })).toBeVisible();
    await page.getByLabel('Número de tarjeta').fill('4111111111111111');
    await page.getByLabel('Nombre en la tarjeta').fill('ANA PEREZ');
    await page.getByLabel('Vencimiento').fill('1235');
    await page.getByLabel('Código de seguridad').fill('123');
    await page.getByRole('button', { name: 'Pagar y emitir mis boletos' }).click();

    // 7. Confirmación con el PNR y la hora de Ecuador.
    await expect(page).toHaveURL(/\/confirmacion\/ORD-E2E0000001$/);
    await expect(page.getByRole('heading', { level: 1, name: 'Tu reserva está confirmada' })).toBeVisible();
    await expect(page.getByText('RAMX7K').first()).toBeVisible();
    await expect(page.getByText('1357200000001')).toBeVisible();
    await expect(page.getByText('09:30').first()).toBeVisible();

    // La compra viajó con un token de pasarela, nunca con el número de tarjeta.
    const compra = calls.bodies[`POST /ofertas/${OFERTA}/compra`]?.[0] as { medio: { token: string } };
    expect(compra.medio.token).toBe('tok_visa_ok');
    expect(JSON.stringify(calls.bodies)).not.toContain('4111111111111111');
  });
});
