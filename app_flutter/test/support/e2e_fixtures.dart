// ignore_for_file: unnecessary_raw_strings
// Fixtures de los escenarios e2e: copia de `frontend/e2e/fixtures/*.json` (que
// desaparecerá con el frontend React) como constantes, para que se lean igual
// en web, Windows y Android sin depender del directorio de trabajo.
import 'dart:convert';

const _disponibilidadJson = r'''
{
  "mercado": "ec",
  "moneda": "USD",
  "sinDisponibilidad": false,
  "trayectos": [
    {
      "sentido": "IDA",
      "origen": "UIO",
      "destino": "GYE",
      "fecha": "2030-06-15",
      "fechasAlternativas": [],
      "itinerarios": [
        {
          "itinerarioId": "11111111-1111-4111-8111-111111111111",
          "numeroVuelo": "RA100",
          "operador": { "nombre": "RAM Alliance" },
          "origen": { "iata": "UIO", "ciudad": "Quito", "nombre": "Mariscal Sucre" },
          "destino": { "iata": "GYE", "ciudad": "Guayaquil", "nombre": "José Joaquín de Olmedo" },
          "salida": "2030-06-15T14:30:00.000Z",
          "llegada": "2030-06-15T15:25:00.000Z",
          "duracionMinutos": 55,
          "escalas": 0,
          "cruceDeDia": false,
          "precioDesde": { "moneda": "USD", "monto": "86.00" },
          "familiaDesde": "BASIC",
          "distintivos": ["RECOMENDADO"],
          "ultimosAsientos": false,
          "agotado": false
        },
        {
          "itinerarioId": "22222222-2222-4222-8222-222222222222",
          "numeroVuelo": "RA102",
          "operador": { "nombre": "RAM Alliance" },
          "origen": { "iata": "UIO", "ciudad": "Quito", "nombre": "Mariscal Sucre" },
          "destino": { "iata": "GYE", "ciudad": "Guayaquil", "nombre": "José Joaquín de Olmedo" },
          "salida": "2030-06-15T19:00:00.000Z",
          "llegada": "2030-06-15T20:00:00.000Z",
          "duracionMinutos": 60,
          "escalas": 0,
          "cruceDeDia": false,
          "precioDesde": { "moneda": "USD", "monto": "94.00" },
          "familiaDesde": "BASIC",
          "distintivos": [],
          "ultimosAsientos": true,
          "agotado": false
        }
      ]
    }
  ]
}
''';

/// `disponibilidad.json`. Devuelve una copia nueva cada vez.
Object? fixtureDisponibilidad() => jsonDecode(_disponibilidadJson);

const _localidadesJson = r'''
[
  { "iata": "UIO", "ciudad": "Quito", "nombre": "Mariscal Sucre", "pais": "EC", "paisNombre": "Ecuador", "zonaHoraria": "America/Guayaquil" },
  { "iata": "GYE", "ciudad": "Guayaquil", "nombre": "José Joaquín de Olmedo", "pais": "EC", "paisNombre": "Ecuador", "zonaHoraria": "America/Guayaquil" },
  { "iata": "GPS", "ciudad": "Galápagos", "nombre": "Seymour", "pais": "EC", "paisNombre": "Ecuador", "zonaHoraria": "Pacific/Galapagos" }
]
''';

/// `localidades.json`. Devuelve una copia nueva cada vez.
Object? fixtureLocalidades() => jsonDecode(_localidadesJson);

const _mapaAsientosJson = r'''
{
  "trayectoId": "11111111-1111-4111-8111-111111111111",
  "numeroVuelo": "RA100",
  "filas": [
    {
      "rowNumber": 1,
      "seats": [
        { "seatNumber": "1A", "isAvailable": true, "status": "AVAILABLE", "characteristics": [] },
        { "seatNumber": "1B", "isAvailable": true, "status": "AVAILABLE", "characteristics": [] }
      ]
    }
  ]
}
''';

/// `mapa-asientos.json`. Devuelve una copia nueva cada vez.
Object? fixtureMapaAsientos() => jsonDecode(_mapaAsientosJson);

const _mercadoJson = r'''
{
  "codigo": "ec",
  "pais": "EC",
  "nombre": "Ecuador",
  "idiomas": ["es"],
  "idiomaPorDefecto": "es",
  "moneda": "USD",
  "decimalesMoneda": 2,
  "productosBuscador": ["VUELO"],
  "mediosPago": [{ "tipo": "TARJETA", "marcas": ["VISA", "MASTERCARD", "AMEX", "DINERS"], "cuotasPermitidas": ["1"], "productos": ["PASAJE"] }],
  "reglasRegulatorias": {},
  "textosLegales": {
    "razonSocial": "RAM Alliance S.A.",
    "terminos": { "version": "2026-01", "url": "/terminos" },
    "privacidad": { "version": "2026-01", "url": "/privacidad" },
    "condicionesTransporte": { "version": "2026-01", "url": "/condiciones-transporte" }
  },
  "identificacionesFiscales": [
    { "tipo": "CEDULA", "etiqueta": "Cédula de identidad", "patron": "^[0-9]{10}$" },
    { "tipo": "RUC", "etiqueta": "RUC (13 dígitos)", "patron": "^[0-9]{13}$" },
    { "tipo": "PASAPORTE", "etiqueta": "Pasaporte", "patron": "" }
  ],
  "activo": true,
  "version": 1
}
''';

/// `mercado.json`. Devuelve una copia nueva cada vez.
Object? fixtureMercado() => jsonDecode(_mercadoJson);

const _ofertaJson = r'''
{
  "ofertaId": "33333333-3333-4333-8333-333333333333",
  "estado": "ABIERTA",
  "mercado": "ec",
  "moneda": "USD",
  "trayectos": [
    {
      "itinerarioId": "11111111-1111-4111-8111-111111111111",
      "numeroVuelo": "RA100",
      "origen": "UIO",
      "destino": "GYE",
      "salida": "2030-06-15T14:30:00.000Z",
      "llegada": "2030-06-15T15:25:00.000Z",
      "familia": "BASIC",
      "total": { "moneda": "USD", "monto": "86.00" }
    }
  ],
  "pasajeros": { "adultos": 1, "jovenes": 0, "ninos": 0, "infantes": 0 },
  "total": { "moneda": "USD", "monto": "86.00" },
  "venceEn": "2030-01-01T00:00:00.000Z",
  "segundosRestantes": 900,
  "faltantes": ["PASAJEROS", "FACTURACION", "CONDICIONES"]
}
''';

/// `oferta.json`. Devuelve una copia nueva cada vez.
Object? fixtureOferta() => jsonDecode(_ofertaJson);

const _ordenJson = r'''
{
  "ordenId": "44444444-4444-4444-8444-444444444444",
  "numeroOrden": "ORD-E2E0000001",
  "pnr": "RAMX7K",
  "estado": "EMITIDA",
  "mercado": "ec",
  "total": { "moneda": "USD", "monto": "86.00" },
  "itinerarios": [
    {
      "numeroVuelo": "RA100",
      "operador": { "nombre": "RAM Alliance" },
      "origen": "UIO",
      "destino": "GYE",
      "salida": "2030-06-15T14:30:00.000Z",
      "llegada": "2030-06-15T15:25:00.000Z",
      "familia": "BASIC"
    }
  ],
  "pasajeros": [
    { "id": "ADT-1", "tipo": "ADULT", "nombres": "Ana María", "apellidos": "Pérez Gómez", "eTicket": "1357200000001", "asientos": [] }
  ],
  "contacto": { "correo": "ana.perez@example.com", "telefono": "+593991234567" },
  "pago": { "estado": "CAPTURADO", "medio": "TARJETA" },
  "creadaEn": "2030-06-01T15:00:00.000Z",
  "historial": ["PENDIENTE_PAGO", "PAGADA", "EMITIDA"]
}
''';

/// `orden.json`. Devuelve una copia nueva cada vez.
Object? fixtureOrden() => jsonDecode(_ordenJson);

const _tarifasJson = r'''
{
  "itinerarioId": "11111111-1111-4111-8111-111111111111",
  "mercado": "ec",
  "moneda": "USD",
  "vigenteHasta": "2030-06-14T23:00:00.000Z",
  "familias": [
    {
      "codigo": "BASIC",
      "nombre": "Basic",
      "cabina": "ECONOMY",
      "precioPorPasajero": [],
      "totalGrupo": { "moneda": "USD", "monto": "86.00" },
      "asientosDisponibles": 40,
      "condiciones": {
        "equipajeMano": { "incluido": false, "kg": 0 },
        "equipajeBodega": { "piezas": 0 },
        "cambio": { "permitido": false },
        "devolucion": { "permitida": false },
        "seleccionAsiento": { "incluida": false },
        "factorAcumulacion": 0.25
      }
    },
    {
      "codigo": "LIGHT",
      "nombre": "Light",
      "cabina": "ECONOMY",
      "precioPorPasajero": [],
      "totalGrupo": { "moneda": "USD", "monto": "112.00" },
      "asientosDisponibles": 32,
      "condiciones": {
        "equipajeMano": { "incluido": true, "kg": 10 },
        "equipajeBodega": { "piezas": 1 },
        "cambio": { "permitido": true },
        "devolucion": { "permitida": false },
        "seleccionAsiento": { "incluida": true },
        "factorAcumulacion": 0.5
      }
    },
    {
      "codigo": "FULL",
      "nombre": "Full",
      "cabina": "ECONOMY",
      "precioPorPasajero": [],
      "totalGrupo": { "moneda": "USD", "monto": "158.00" },
      "asientosDisponibles": 20,
      "condiciones": {
        "equipajeMano": { "incluido": true, "kg": 10 },
        "equipajeBodega": { "piezas": 2 },
        "cambio": { "permitido": true },
        "devolucion": { "permitida": true },
        "seleccionAsiento": { "incluida": true },
        "factorAcumulacion": 1
      }
    }
  ]
}
''';

/// `tarifas.json`. Devuelve una copia nueva cada vez.
Object? fixtureTarifas() => jsonDecode(_tarifasJson);
