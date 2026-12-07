import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:ram_alliance_app/core/files/save_file.dart';

import '../../support/fakes.dart';

/// Los dos anchos que cubren las pruebas del back office: escritorio y móvil.
const wideSize = Size(1280, 1000);
const compactSize = Size(360, 800);

String adminToken() => makeJwt(roles: const ['CUSTOMER', 'ADMIN']);

/// Un guardador de archivos que anota lo que se le pide guardar.
class FakeFileSaver implements FileSaver {
  final saved = <({String filename, String content, String mimeType})>[];

  @override
  Future<SavedFile> saveText({
    required String filename,
    required String content,
    String mimeType = 'text/csv',
  }) async {
    saved.add((filename: filename, content: content, mimeType: mimeType));
    return SavedFile(name: filename);
  }
}

Map<String, Object?> dashboardJson({int dias = 30}) => {
  'dias': dias,
  'moneda': 'USD',
  'generadoEn': '2026-11-30T17:31:34.273Z',
  'desde': '2026-11-01',
  'hasta': '2026-11-30',
  'kpis': {
    'ingresosMinor': 23920,
    'ordenesEmitidas': 3,
    'ticketPromedioMinor': 7973,
    'pasajeros': 1799,
    'conversion': 0.75,
    'tasaCancelacion': 0.3,
    'reembolsosMinor': 0,
    'ocupacionFutura': 0.318,
    'vuelosAgotados': 8,
    'rechazoDePago': 0,
  },
  'serie': [
    for (var i = 1; i <= 12; i++)
      {
        'fecha': '2026-11-${i.toString().padLeft(2, '0')}',
        'ordenes': i % 4,
        'emitidas': i % 4,
        'ingresosMinor': (i % 4) * 7973,
        'ofertas': i % 5,
        'cancelaciones': i % 3 == 0 ? 1 : 0,
      },
  ],
  'embudo': [
    {'etapa': 'Ofertas creadas', 'valor': 4},
    {'etapa': 'Ofertas pagadas', 'valor': 3},
    {'etapa': 'Órdenes emitidas', 'valor': 3},
    {'etapa': 'Reservas canceladas', 'valor': 0},
  ],
  'ordenesPorEstado': {'EMITIDA': 3, 'REEMBOLSADA': 1},
  'pagosPorEstado': {'CAPTURADO': 3},
  'ofertasPorEstado': {'PAGADA': 3, 'VENCIDA': 1},
  'notificacionesPorEstado': {'ENVIADO': 5},
  'pasajerosPorTipo': {'ADULT': 1799, 'CHILD': 12},
  'topRutas': [
    {'ruta': 'BOG-SCL', 'reservas': 480, 'canceladas': 2, 'ingresos': 445003.6},
    {'ruta': 'UIO-GYE', 'reservas': 83, 'canceladas': 0, 'ingresos': 16901.8},
  ],
  'ocupacionPorRuta': [
    {
      'ruta': 'BOG-SCL',
      'vuelos': 90,
      'capacidad': 16200,
      'libres': 1941,
      'agotados': 4,
      'ocupacion': 0.9402,
    },
    {
      'ruta': 'UIO-GYE',
      'vuelos': 1440,
      'capacidad': 213840,
      'libres': 142893,
      'agotados': 1,
      'ocupacion': 0.3318,
    },
  ],
  'posventa': {
    'maletasExtra': 2,
    'ingresosEquipajeMinor': 3000,
    'cambiosDeFecha': 1,
    'cancelaciones': 1,
    'checkIns': 4,
  },
  'webhooks': {
    'entregasPendientes': 1,
    'entregasEntregadas': 9,
    'entregasMuertas': 2,
  },
};

Map<String, Object?> ordenJson(String numero, {String pnr = 'BMV9XB'}) => {
  'ordenId': 'id-$numero',
  'numeroOrden': numero,
  'pnr': pnr,
  'estado': 'EMITIDA',
  'mercado': 'ec',
  'total': {'moneda': 'USD', 'monto': '78.20'},
  'itinerarios': [
    {
      'numeroVuelo': 'LA2500',
      'operador': {'codigo': 'LA', 'nombre': 'LATAM Airlines'},
      'origen': 'UIO',
      'destino': 'GYE',
      'salida': '2026-12-01T11:00:00.000Z',
      'llegada': '2026-12-01T11:50:00.000Z',
      'familia': 'BASIC',
    },
  ],
  'pasajeros': [
    {
      'id': 'ADT-1',
      'tipo': 'ADULT',
      'nombres': 'ANA MARIA',
      'apellidos': 'PEREZ',
      'eTicket': '2856029574530',
      'qr': 'v1.2856029574530.$pnr.QwI6kAIpiCs8ZtkPeetxLA',
      'asientos': [
        {'numeroVuelo': 'LA2500', 'asiento': '3C'},
      ],
    },
  ],
  'contacto': {'correo': 'ana.prueba@example.com', 'telefono': '+593991234567'},
  'pago': {'marca': 'VISA', 'ultimos4': '4242', 'cuotas': 1},
  'creadaEn': '2026-11-30T15:35:40.986Z',
  'historial': [
    {'estado': 'PENDIENTE_PAGO', 'en': '2026-11-30T15:35:40.986Z'},
    {
      'estado': 'EMITIDA',
      'en': '2026-11-30T15:35:41.007Z',
      'motivo': 'Reserva creada y billetes emitidos',
    },
  ],
  'comprador': 'cliente',
  'canal': 'WEB',
};

Map<String, Object?> vueloJson(
  String id,
  String codigo, {
  String estado = 'SCHEDULED',
  int libres = 69,
  int reservados = 0,
}) => {
  'vueloId': id,
  'codigoVuelo': codigo,
  'aerolinea': 'LATAM Airlines',
  'origen': 'LOH',
  'destino': 'UIO',
  'salida': '2026-12-01T00:00:00.000Z',
  'llegada': '2026-12-01T01:00:00.000Z',
  'duracionMinutos': 60,
  'precioBaseUsd': 69,
  'asientosDisponibles': libres,
  'capacidadTotal': 96,
  'asientosReservados': reservados,
  'estado': estado,
  'puertaSalida': estado == 'DELAYED' ? 'B12' : null,
  'salidaEstimada': estado == 'DELAYED' ? '2026-12-01T02:00:00.000Z' : null,
  'retrasoMinutos': null,
};

Map<String, Object?> asientosJson(String id) => {
  'vueloId': id,
  'codigoVuelo': 'LA2473',
  'origen': 'LOH',
  'destino': 'UIO',
  'salida': '2026-12-01T00:00:00.000Z',
  'capacidadTotal': 96,
  'reservados': [
    {'asiento': '1B', 'pnr': 'BMV9XB', 'numeroOrden': 'ORD-888E4T58TB'},
  ],
  'filas': [
    for (var r = 1; r <= 3; r++)
      {
        'rowNumber': r,
        'seats': [
          for (final c in ['A', 'B', 'C', 'D', 'E', 'F'])
            {
              'seatNumber': '$r$c',
              'isAvailable': !(r == 1 && c == 'B'),
              'characteristics': r == 1 ? ['EXTRA_LEGROOM'] : <String>[],
            },
        ],
      },
  ],
};

Map<String, Object?> reservaJson(
  String id,
  String pnr, {
  String status = 'CONFIRMED',
  String traveller = 'trav-1',
}) => {
  'bookingId': id,
  'pnr': pnr,
  'status': status,
  'canal': 'DIRECTO',
  'socio': null,
  'paymentReference': 'auth_af52df358f08496dae72ec28',
  'paymentProvider': null,
  'total': {'currency': 'USD', 'total': '78.20'},
  'importes': {
    'moneda': 'USD',
    'base': '68.00',
    'impuestos': '10.20',
    'total': '78.20',
    'reembolso': null,
    'penalidad': null,
  },
  'creadaEn': '2026-11-30T20:35:40.986Z',
  'vuelos': [
    {
      'vueloId': 'v-1',
      'codigoVuelo': 'LA2500',
      'origen': 'UIO',
      'destino': 'GYE',
      'salida': '2026-12-01T11:00:00.000Z',
      'estado': 'SCHEDULED',
    },
  ],
  'pasajeros': [
    {
      'passengerId': 'p-$id',
      'travellerId': traveller,
      'nombre': 'ANA MARIA PEREZ',
      'tipoDocumento': 'NATIONAL_ID',
      'documento': '*******065',
      'asientos': [
        {'vueloId': 'v-1', 'asiento': '3C'},
      ],
      'checkIn': false,
    },
  ],
  'billetes': 1,
};

Map<String, Object?> aeropuertoJson(String iata, String ciudad) => {
  'iata': iata,
  'ciudad': ciudad,
  'nombre': 'Aeropuerto de $ciudad',
  'pais': 'EC',
  'paisNombre': 'Ecuador',
  'zonaHoraria': 'America/Guayaquil',
  'vuelos': 12,
};

List<Map<String, Object?>> localidadesJson() => [
  {
    'iata': 'UIO',
    'ciudad': 'Quito',
    'nombre': 'Mariscal Sucre',
    'pais': 'EC',
    'paisNombre': 'Ecuador',
    'zonaHoraria': 'America/Guayaquil',
  },
  {
    'iata': 'GYE',
    'ciudad': 'Guayaquil',
    'nombre': 'José Joaquín de Olmedo',
    'pais': 'EC',
    'paisNombre': 'Ecuador',
    'zonaHoraria': 'America/Guayaquil',
  },
];

/// Busca entre las peticiones hechas las de [method] a [path].
List<RequestOptions> requestsTo(
  FakeAdapter adapter,
  String method,
  String path,
) => [
  for (final r in adapter.requests)
    if (r.method == method && r.path == path) r,
];
