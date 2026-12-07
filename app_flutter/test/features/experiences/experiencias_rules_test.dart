import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/experiences/domain/experiencias_rules.dart';

/// Port de `frontend/tests/unit/experiencias.test.ts`.
ReservaDraft _base({
  String fecha = '2999-01-15',
  String hora = '10:30',
  String cantidad = '2',
  String nombre = 'Ana Paz',
  String correo = 'ana@example.com',
  String numero = '1712345678',
  String razon = 'Ana Paz',
  String direccion = 'Av. Amazonas 123',
}) => ReservaDraft(
  fecha: fecha,
  hora: hora,
  cantidad: cantidad,
  nombre: nombre,
  correo: correo,
  tipoIdentificacion: 'CEDULA',
  numeroIdentificacion: numero,
  razonSocial: razon,
  direccion: direccion,
);

void main() {
  setUpAll(initTime);

  group('validateReserva', () {
    test('acepta una reserva completa', () {
      expect(validateReserva(_base()), isEmpty);
      expect(validateReserva(_base(hora: '')), isEmpty);
    });

    test('rechaza una fecha pasada y acepta hoy', () {
      expect(
        validateReserva(_base(fecha: '2020-01-01'))['fecha'],
        'La fecha no puede ser pasada.',
      );
      expect(validateReserva(_base(fecha: todayEcuador())), isEmpty);
      expect(
        validateReserva(_base(fecha: ''))['fecha'],
        'Elige la fecha de la experiencia.',
      );
      expect(
        validateReserva(_base(fecha: '2999-02-31'))['fecha'],
        'Ingresa una fecha válida.',
      );
    });

    test('mantiene las personas entre 1 y 10', () {
      expect(
        validateReserva(_base(cantidad: '0'))['cantidad'],
        'Mínimo 1 persona.',
      );
      expect(
        validateReserva(_base(cantidad: '11'))['cantidad'],
        'Máximo 10 personas por reserva.',
      );
      expect(
        validateReserva(_base(cantidad: '1.5'))['cantidad'],
        'Usa un número entero.',
      );
      expect(
        validateReserva(_base(cantidad: ''))['cantidad'],
        'Indica cuántas personas.',
      );
      expect(
        validateReserva(_base(cantidad: 'dos'))['cantidad'],
        'Indica cuántas personas.',
      );
      expect(validateReserva(_base(cantidad: '10')), isEmpty);
    });

    test('la hora es opcional pero estricta si se escribe', () {
      expect(
        validateReserva(_base(hora: '25:00'))['hora'],
        'Usa el formato HH:MM, por ejemplo 10:30.',
      );
      expect(validateReserva(_base(hora: '23:59')), isEmpty);
    });

    test('exige contacto y facturación válidos', () {
      final out = validateReserva(
        _base(
          nombre: 'A',
          correo: 'no-es-correo',
          numero: 'ab',
          razon: '',
          direccion: '',
        ),
      );
      expect(out['nombre'], 'Ingresa tu nombre completo.');
      expect(out['correo'], 'Ingresa un correo válido.');
      expect(out['razonSocial'], 'Ingresa el nombre o razón social.');
      expect(out['direccion'], 'Ingresa la dirección fiscal.');
      expect(
        out['numeroIdentificacion'],
        'Ingresa el número de identificación fiscal.',
      );
      expect(
        validateReserva(_base(numero: 'ab#cd'))['numeroIdentificacion'],
        startsWith('Usa solo letras'),
      );
    });
  });

  group('ayudas', () {
    test('calcula el total en centavos enteros', () {
      expect(totalEstimado(const Monto(monto: '19.99'), 3).monto, '59.97');
      expect(totalEstimado(const Monto(monto: '0.10'), 3).monto, '0.30');
    });

    test(
      'valida el número fiscal contra el patrón y nunca bloquea uno roto',
      () {
        expect(validateTaxId('1712345678', r'\d{10}'), isNull);
        expect(
          validateTaxId('17123', r'\d{10}'),
          'El número no corresponde al tipo de identificación elegido.',
        );
        expect(validateTaxId('abc', null), isNull);
        expect(validateTaxId('abc', '('), isNull);
      },
    );

    test('sabe qué errores queman la Idempotency-Key', () {
      expect(
        consumesKey(ProblemDetails(status: 402, code: 'PAYMENT_DECLINED')),
        isTrue,
      );
      expect(
        consumesKey(
          ProblemDetails(
            status: 502,
            code: 'EXTERNAL_RESERVATION_FAILED_COMPENSATED',
          ),
        ),
        isTrue,
      );
      expect(
        consumesKey(ProblemDetails(status: 409, code: 'PRICE_CHANGED')),
        isTrue,
      );
      expect(consumesKey(ProblemDetails.unavailable()), isFalse);
      expect(consumesKey(Exception('x')), isFalse);
    });

    test('nombra los estados y solo deja cancelar las confirmadas gratis', () {
      expect(estadoReserva('CONFIRMADA').label, 'Confirmada');
      expect(
        estadoReserva('FALLIDA_COMPENSADA').label,
        'No realizada (sin cobro)',
      );
      expect(estadoReserva('???').label, 'En proceso');
      expect(
        puedeCancelarReserva('CONFIRMADA', cancelacionGratis: true),
        isTrue,
      );
      expect(
        puedeCancelarReserva('CONFIRMADA', cancelacionGratis: false),
        isFalse,
      );
      expect(
        puedeCancelarReserva('CONFIRMADA', cancelacionGratis: null),
        isFalse,
      );
      expect(
        puedeCancelarReserva('CANCELADA', cancelacionGratis: true),
        isFalse,
      );
      expect(
        puedeCancelarReserva('FALLIDA_COMPENSADA', cancelacionGratis: true),
        isFalse,
      );
      expect(
        sinCancelacionGratis('CONFIRMADA', cancelacionGratis: false),
        isTrue,
      );
      expect(
        sinCancelacionGratis('CONFIRMADA', cancelacionGratis: true),
        isFalse,
      );
      expect(
        sinCancelacionGratis('CANCELADA', cancelacionGratis: false),
        isFalse,
      );
    });
  });
}
