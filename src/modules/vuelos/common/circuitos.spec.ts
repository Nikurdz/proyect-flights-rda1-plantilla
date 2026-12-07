import { CircuitoAbiertoError, RegistroCircuitos } from './circuitos';

describe('RegistroCircuitos', () => {
  let registro: RegistroCircuitos;
  beforeEach(() => {
    registro = new RegistroCircuitos({ resetMs: 80, volumen: 3, umbralPorcentaje: 50, ventanaMs: 10_000 });
  });
  afterEach(() => registro.limpiar());

  const falla = () => Promise.reject(new Error('down'));
  const espera = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

  it('is CERRADO for an unknown destination', () => {
    expect(registro.estado('nadie')).toBe('CERRADO');
    expect(registro.peorEstado()).toBe('CERRADO');
  });

  it('opens after the failures, rejects without calling, goes half-open after the reset and closes on success', async () => {
    for (let i = 0; i < 3; i++) await expect(registro.ejecutar('booking-stock', falla)).rejects.toThrow('down');
    expect(registro.estado('booking-stock')).toBe('ABIERTO');
    expect(registro.peorEstado()).toBe('ABIERTO');

    const accion = jest.fn(async () => 'ok');
    await expect(registro.ejecutar('booking-stock', accion)).rejects.toBeInstanceOf(CircuitoAbiertoError);
    expect(accion).not.toHaveBeenCalled();

    await espera(120);
    expect(registro.estado('booking-stock')).toBe('SEMIABIERTO');
    expect(registro.peorEstado()).toBe('SEMIABIERTO');
    await expect(registro.ejecutar('booking-stock', accion)).resolves.toBe('ok');
    expect(registro.estado('booking-stock')).toBe('CERRADO');
    expect(registro.todos()).toEqual([{ destino: 'booking-stock', estado: 'CERRADO' }]);
  });

  it('a failed trial reopens the circuit', async () => {
    for (let i = 0; i < 3; i++) await expect(registro.ejecutar('x', falla)).rejects.toThrow();
    await espera(120);
    await expect(registro.ejecutar('x', falla)).rejects.toThrow('down');
    expect(registro.estado('x')).toBe('ABIERTO');
  });

  it('errors the caller says are not failures do not open it, and circuits are independent', async () => {
    class Negocio extends Error {}
    for (let i = 0; i < 6; i++) {
      await expect(registro.ejecutar('webhook:a', () => Promise.reject(new Negocio('4xx')), { esFallo: (e) => !(e instanceof Negocio) })).rejects.toBeInstanceOf(Negocio);
    }
    expect(registro.estado('webhook:a')).toBe('CERRADO');
    for (let i = 0; i < 3; i++) await expect(registro.ejecutar('webhook:b', falla)).rejects.toThrow();
    expect(registro.estado('webhook:b')).toBe('ABIERTO');
    expect(registro.estado('webhook:a')).toBe('CERRADO');
  });
});
