import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_models.dart';
import 'package:ram_alliance_app/features/admin/domain/observability_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/system_models.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';
import 'package:ram_alliance_app/features/admin/domain/users_logic.dart';

import 'admin_system_fixtures.dart';

void main() {
  setUpAll(initTime);

  group('facturas', () {
    test('etiquetas de origen, estado y tipo de línea', () {
      expect(origenFacturaLabel('ORDEN'), 'Vuelo');
      expect(origenFacturaLabel('EXPERIENCIA'), 'Experiencia');
      expect(origenFacturaLabel('OTRO'), 'OTRO');
      expect(estadoFacturaLabel('EMITIDA'), 'Emitida');
      expect(estadoFacturaLabel('ANULADA'), 'Anulada');
      expect(tipoLineaLabel('TARIFA'), 'Tarifa');
      expect(tipoLineaLabel('EQUIPAJE'), 'Equipaje');
      expect(tipoLineaLabel('EXPERIENCIA'), 'Experiencia');
      expect(tipoLineaLabel('X'), 'X');
    });

    test('lee la factura con sus líneas, IVA y totales', () {
      final f = Factura.fromJson(facturaJson('FAC-1', detalles: true));
      expect(f.emitida, isTrue);
      expect(f.subtotal.monto, '68.00');
      expect(f.iva.monto, '10.20');
      expect(f.total.monto, '78.20');
      expect(f.detalles, hasLength(2));
      expect(f.detalles.last.cantidad, 2);
      expect(f.detalles.last.precioUnitario.monto, '10.00');
      // Subtotal + IVA = lo cobrado (lo que garantiza el backend al emitir).
      expect(sumDecimals([f.subtotal.monto, f.iva.monto]), f.total.monto);
      final list = FacturasPagina.fromJson(facturasJson());
      expect(list.items, hasLength(2));
      expect(list.items.last.emitida, isFalse);
      expect(list.totalEmitido.monto, '78.20');
    });

    test('suma importes en unidades menores, sin decimales binarios', () {
      expect(sumDecimals(['1.50', '0.25']), '1.75');
      expect(sumDecimals(['0.10', '0.20']), '0.30');
      expect(sumDecimals(['x', '2.00']), '2.00');
      expect(sumDecimals(const []), '0.00');
    });
  });

  group('conciliación de Booking', () {
    test('el periodo por defecto es el mes de Ecuador hasta hoy', () {
      // 2026-12-01 03:00 UTC sigue siendo 30 de noviembre en Ecuador.
      final r = currentMonthRange(DateTime.utc(2026, 12, 1, 3));
      expect(r.desde, '2026-11-01');
      expect(r.hasta, '2026-11-30');
      final f = ConciliacionForm.currentMonth(DateTime.utc(2026, 12, 1, 6));
      expect(f.desde, '2026-12-01');
      expect(f.hasta, '2026-12-01');
    });

    test('los filtros descartan lo vacío y envían soloAlertas como true', () {
      expect(toConciliacionFilters(const ConciliacionForm()), isEmpty);
      final filters = toConciliacionFilters(
        const ConciliacionForm(
          desde: '2026-11-01',
          hasta: '2026-11-30',
          partnerId: '  booking ',
          estado: 'CANCELLED',
          soloAlertas: true,
        ),
      );
      expect(filters, {
        'desde': '2026-11-01',
        'hasta': '2026-11-30',
        'partnerId': 'booking',
        'estado': 'CANCELLED',
        'soloAlertas': 'true',
      });
      // Un día incompleto (se está escribiendo) no se envía.
      expect(
        toConciliacionFilters(const ConciliacionForm(desde: '2026-1')),
        isEmpty,
      );
      // El periodo no cuenta como filtro activo.
      expect(activeConciliacionFilters(filters), 3);
    });

    test('dos formularios iguales son la misma consulta', () {
      expect(
        const ConciliacionForm(desde: '2026-11-01'),
        const ConciliacionForm(desde: '2026-11-01'),
      );
      expect(
        const ConciliacionForm(desde: '2026-11-01').hashCode,
        const ConciliacionForm(desde: '2026-11-01').hashCode,
      );
    });

    test('lee las ventas, la alerta de IVA y la nota de crédito', () {
      final page = ConciliacionPagina.fromJson(conciliacionJson());
      expect(page.totalPaginas, 2);
      final a = page.items.first;
      expect(a.ivaAlerta, isTrue);
      expect(
        ivaAlertaDetalle(a),
        'Nuestro IVA 9.00 · 15 % de la base 10.20 · Booking (incluido) 10.20',
      );
      final b = page.items.last;
      expect(b.notaCredito?.numero, 'NC-BBB222');
      expect(b.notaCredito?.penalidad, '68.00');
      expect(b.estado, 'CANCELLED');
    });

    test('el resumen suma equipaje y cambios de fecha y marca el truncado', () {
      final r = ConciliacionResumen.fromJson(
        conciliacionResumenJson(truncado: true),
      );
      expect(r.truncado, isTrue);
      expect(equipajeYCambios(r.total), '1.75');
      expect(r.total.alertasIva, 1);
      expect(r.dias.single.fecha, '2026-11-30');
      expect(r.dias.single.totales.neto, '146.20');
    });
  });

  group('usuarios', () {
    const ok = NewUserDraft(
      nombres: 'Ana',
      apellidos: 'Pérez',
      correo: 'ana@example.com',
      contrasena: 'clave-segura-1',
      fechaNacimiento: '1990-05-17',
      telefono: '+593999999999',
    );

    test('un alta válida no tiene errores', () {
      expect(validateNewUser(ok, today: '2026-11-30'), isEmpty);
      expect(ok.roles, ['CUSTOMER']);
      expect(const NewUserDraft(esAdmin: true).roles, ['CUSTOMER', 'ADMIN']);
    });

    test('explica cada campo con el texto de React', () {
      final e = validateNewUser(const NewUserDraft(), today: '2026-11-30');
      expect(e['correo'], 'Ingresa el correo.');
      expect(e['contrasena'], 'Usa al menos 10 caracteres.');
      expect(e['nombres'], 'Ingresa los nombres.');
      expect(e['apellidos'], 'Ingresa los apellidos.');
      expect(e['fechaNacimiento'], 'Ingresa la fecha de nacimiento.');
      expect(e.containsKey('telefono'), isFalse);
    });

    test('contraseña: letra y número; correo y teléfono con formato', () {
      String? pass(String p) => validateNewUser(
        NewUserDraft(
          nombres: 'a',
          apellidos: 'b',
          correo: 'a@b.co',
          contrasena: p,
          fechaNacimiento: '1990-01-01',
        ),
        today: '2026-11-30',
      )['contrasena'];
      expect(pass('1234567890'), 'Incluye al menos una letra.');
      expect(pass('abcdefghijk'), 'Incluye al menos un número.');
      expect(pass('abcdefghi1'), isNull);
      expect(pass('a1${'x' * 130}'), 'Usa como máximo 128 caracteres.');
      final bad = validateNewUser(
        const NewUserDraft(correo: 'sin-arroba', telefono: '0999999999'),
        today: '2026-11-30',
      );
      expect(bad['correo'], 'Ingresa un correo válido.');
      expect(
        bad['telefono'],
        'Usa el formato internacional, por ejemplo +593999999999.',
      );
    });

    test('la fecha de nacimiento debe existir y ser pasada', () {
      String? born(String d) => validateNewUser(
        NewUserDraft(fechaNacimiento: d),
        today: '2026-11-30',
      )['fechaNacimiento'];
      expect(born('2026-11-30'), 'La fecha de nacimiento debe ser pasada.');
      expect(born('2027-01-01'), 'La fecha de nacimiento debe ser pasada.');
      expect(born('2026-02-31'), 'Ingresa una fecha válida.');
      expect(born('17/05/1990'), 'Ingresa una fecha válida.');
      expect(born('2026-11-29'), isNull);
    });

    test('un administrador no puede quitarse su propio rol', () {
      expect(puedeQuitarseElRol(esAdmin: true, esUnoMismo: true), isFalse);
      expect(puedeQuitarseElRol(esAdmin: true, esUnoMismo: false), isTrue);
      expect(puedeQuitarseElRol(esAdmin: false, esUnoMismo: true), isTrue);
    });

    test('LAST_ADMIN y el correo repetido se explican', () {
      ProblemDetails p(String code, int status) =>
          ProblemDetails(status: status, code: code);
      expect(
        adminErrorMessage(p('LAST_ADMIN', 409), AdminContext.roles),
        contains('dejar el sistema sin administradores'),
      );
      expect(
        adminErrorMessage(
          p('EMAIL_ALREADY_REGISTERED', 409),
          AdminContext.crearUsuario,
        ),
        'Ya existe un usuario con ese correo. Usa otro correo.',
      );
      expect(
        adminErrorMessage(p('X', 409), AdminContext.reintentarWebhook),
        contains('ya fue confirmada'),
      );
      expect(
        adminErrorMessage(p('X', 400), AdminContext.exportarConciliacion),
        contains('Algún filtro no es válido'),
      );
    });
  });

  group('trazabilidad', () {
    test(
      'estadoTraza da texto y tono; uno desconocido se muestra tal cual',
      () {
        expect(estadoTraza('OK').tone, AuditTone.success);
        expect(estadoTraza('COMPENSADA').label, 'Compensada');
        expect(estadoTraza('COMPENSADA').tone, AuditTone.warning);
        expect(estadoTraza('ERROR').tone, AuditTone.danger);
        expect(estadoTraza('EN_CURSO').label, 'En curso');
        expect(estadoTraza('RARO').label, 'RARO');
        expect(estadoTraza('RARO').tone, AuditTone.neutral);
      },
    );

    test('fuente, ids y estados de paso', () {
      expect(fuenteLabel('evento'), 'Evento');
      expect(fuenteLabel('saga'), 'Saga');
      expect(fuenteLabel('admin'), 'Administración');
      expect(fuenteLabel('x'), 'x');
      expect(abbreviateId('0a1b2c3d-1111-2222'), '0a1b2c3d-1…');
      expect(abbreviateId('corto'), 'corto');
      expect(abbreviateId(null), '');
      expect(pasoEstado('ok').tone, AuditTone.success);
      expect(pasoEstado('FALLIDO').tone, AuditTone.danger);
      expect(pasoEstado('COMPENSADO').label, 'Compensado');
      expect(pasoEstado('RARO').label, 'RARO');
    });

    test('duraciones y filtro de solicitud', () {
      expect(formatDuration(850), '850 ms');
      expect(formatDuration(12400), '12,4 s');
      expect(cleanCorrelation('   '), isNull);
      expect(cleanCorrelation('  abc-123 '), 'abc-123');
      expect(cleanCorrelation('x' * 300), hasLength(120));
    });

    test('los filtros no envían campos en blanco', () {
      expect(toTrazaFiltros(const TrazaForm()), isEmpty);
      expect(
        toTrazaFiltros(
          const TrazaForm(
            numero: ' BMV9XB ',
            correlationId: 'c-1',
            actor: 'u-1',
            tipo: 'acceso',
            fuente: 'saga',
            desde: '2026-11-01',
            hasta: '2026-11-3',
          ),
        ),
        {
          'numero': 'BMV9XB',
          'correlationId': 'c-1',
          'actor': 'u-1',
          'tipo': 'acceso',
          'fuente': 'saga',
          'desde': '2026-11-01',
        },
      );
    });

    test('las flechas de un flujo van en orden y las del mapa en rojo', () {
      final flujo = TrazaFlujo.fromJson(flujoJson());
      final edges = flowEdges(flujo.aristas);
      expect([for (final e in edges) e.orden], [1, 2, 3, 4]);
      expect(edges.first.numero, 1);
      final mapa = mapEdges(TrazaMapa.fromJson(mapaJson()).enlaces);
      expect(mapa.first.etiqueta, '11 llamadas');
      expect(mapa.last.etiqueta, '9 llamadas, 2 con error');
      expect(mapa.last.estado, 'ERROR');
      expect(mapa.last.numero, 9);
    });

    test('un nodo que solo aparece en una flecha se dibuja con su id', () {
      final flujo = TrazaFlujo.fromJson(flujoJson());
      final edges = flowEdges(flujo.aristas);
      final withExtra = nodesWithEdgeEnds(flujo.nodos.take(1).toList(), edges);
      expect(withExtra.map((n) => n.id), containsAll(['web', 'api', 'pagos']));
      expect(withExtra.firstWhere((n) => n.id == 'api').etiqueta, 'api');
      expect(withExtra.firstWhere((n) => n.id == 'api').tipo, 'servicio');
    });

    test('lee la línea de tiempo con los pasos de una saga', () {
      final p = TrazaPagina.fromJson(trazaJson());
      expect(p.items.first.esSaga, isFalse);
      expect(p.items.last.esSaga, isTrue);
      expect(p.items.last.pasos, hasLength(2));
      expect(p.items.last.key, 'saga-s1');
      expect(p.siguiente, isNotNull);
    });
  });

  group('observabilidad', () {
    test('formatRate muestra un porcentaje o un guion', () {
      expect(formatRate(0.0123), matches(RegExp(r'^1,2\s?%$')));
      expect(formatRate(0), matches(RegExp(r'^0\s?%$')));
      expect(formatRate(0.318), '31,8 %');
      expect(formatRate(null), '—');
    });

    test('tonos: menos es mejor y sin datos queda neutro', () {
      expect(rateTone(0.01, 0.05, 0.15), Tone.success);
      expect(rateTone(0.08, 0.05, 0.15), Tone.warning);
      expect(rateTone(0.2, 0.05, 0.15), Tone.danger);
      expect(rateTone(null, 0.05, 0.15), Tone.secondary);
      expect(pendingTone(0), Tone.success);
      expect(pendingTone(3), Tone.warning);
      expect(pendingTone(25), Tone.danger);
    });

    test('formatUptime muestra las dos unidades mayores', () {
      expect(formatUptime(42), '42 s');
      expect(formatUptime(3725), '1 h 2 min');
      expect(formatUptime(90000), '1 d 1 h');
      expect(formatUptime(600), '10 min');
    });

    test('barPercent escala al mayor y deja visible lo pequeño', () {
      expect(barPercent(50, 100), 50);
      expect(barPercent(0, 100), 0);
      expect(barPercent(1, 1000), 3);
      expect(barPercent(5, 0), 0);
    });

    test('etiquetas de estados y procesos', () {
      expect(paymentStateLabel('CAPTURA_PENDIENTE'), 'Captura pendiente');
      expect(offerStateLabel('EN_PAGO'), 'En pago');
      expect(holdStateLabel('CONSUMED'), 'Convertida en reserva');
      expect(notificationStateLabel('FALLIDO'), 'Fallida');
      expect(jobLabel('webhook-dispatcher'), 'Entrega de webhooks');
      expect(jobLabel('otro'), 'otro');
      expect(webhookStateInfo('SIN_CONFIGURAR').tone, Tone.warning);
      expect(stockModeInfo('GRPC').label, 'Activo (por gRPC)');
      expect(shortRoute('GET /api/v1/admin/vuelos'), 'GET /admin/vuelos');
    });

    test('el resumen cuenta lo que hay por revisar', () {
      final ok = ObservabilidadResumen.fromJson(obsResumenJson());
      expect(ok.porRevisar, 0);
      final late = ObservabilidadResumen.fromJson(
        obsResumenJson(capturaPendiente: 3),
      );
      expect(late.porRevisar, 3);
      expect(late.rechazoDePago, 0.2);
      expect(late.ingresos.single.ordenes, 3);
    });

    test('el runtime lee las integraciones con Booking', () {
      final r = ObservabilidadRuntime.fromJson(obsRuntimeJson());
      expect(r.bookingWebhook?.estado, 'SUSCRITO');
      expect(r.bookingStock?.modo, 'HTTP');
      expect(r.bookingStock?.ultimaRonda?.enviados, 8);
      expect(r.bookingStock?.ultimoRechazo?.texto, 'vuelo X');
      expect(r.jobs['reconciliacion']?.lastError, 'timeout');
      expect(r.consumerFailures['ClienteRegistrado'], 1);
      // Una API sin integraciones tampoco rompe.
      final bare = ObservabilidadRuntime.fromJson({'uptimeSeconds': 1});
      expect(bare.bookingStock, isNull);
      expect(bare.routes, isEmpty);
    });
  });
}
