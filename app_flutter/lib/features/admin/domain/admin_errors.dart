/// Textos específicos de las respuestas 409/422 del back office. Portado de
/// `frontend/src/features/admin/admin-errors.ts` (las partes de estas páginas).
library;

import 'package:ram_alliance_app/core/api/problem_details.dart';

/// En qué acción falló la llamada.
enum AdminContext {
  crearAeropuerto,
  crearVuelo,
  editarVuelo,
  eliminarVuelo,
  cancelarVuelo,
  reprogramarVuelo,
  estadoVuelo,
  checkinReserva,
  cotizarReserva,
  cancelarReserva,
  exportarReservas,
  crearUsuario,
  roles,
  reintentarWebhook,
  exportarConciliacion,
}

/// Mensaje propio para [error] en [context], o `null` si basta el genérico del
/// código del problema.
String? adminErrorMessage(Object? error, AdminContext context) {
  if (error is! ProblemDetails) return null;
  final counter = _counterMessage(error, context);
  if (counter != null) return counter;

  if (context == AdminContext.crearAeropuerto) {
    if (error.status == 409) return 'Ya existe un aeropuerto con ese código.';
    if (error.status == 422) {
      return 'Falta la confirmación. Confirma el alta e intenta de nuevo.';
    }
    if (error.status == 400) {
      const campos = {
        'iata': 'código IATA',
        'ciudad': 'ciudad',
        'nombre': 'nombre del aeropuerto',
        'pais': 'país',
        'paisNombre': 'nombre del país',
        'zonaHoraria': 'zona horaria (debe ser una zona IANA real)',
        'confirmar': 'confirmación',
      };
      final names = [
        for (final p in error.invalidParams) campos[p.name] ?? p.label,
      ];
      return names.isNotEmpty
          ? 'Revisa estos datos: ${names.join(', ')}.'
          : 'Algún dato no es válido. Revísalo e intenta de nuevo.';
    }
    return null;
  }

  if (error.code == 'EMAIL_ALREADY_REGISTERED') {
    return 'Ya existe un usuario con ese correo. Usa otro correo.';
  }
  if (error.code == 'LAST_ADMIN') {
    return 'No se puede quitar el rol: no puedes quitártelo a ti mismo ni '
        'dejar el sistema sin administradores.';
  }
  if (error.code == 'FLIGHT_IN_USE') {
    return 'Este vuelo tiene reservas o retenciones, por eso no se puede '
        'eliminar. Usa «Cancelar vuelo»: lo cierra a la venta y reembolsa sus '
        'reservas.';
  }
  if (error.status == 422) {
    return context == AdminContext.crearVuelo
        ? 'El origen o el destino no existe en el catálogo de aeropuertos. '
              'Elige otro.'
        : 'Algún dato no es válido. Revísalo e intenta de nuevo.';
  }
  if (error.status == 409) {
    switch (context) {
      case AdminContext.crearVuelo:
        return 'Ya existe un vuelo con ese código a esa misma hora. Cambia el '
            'código o la hora de salida.';
      case AdminContext.editarVuelo:
        return 'No se pudo editar: la capacidad no puede ser menor que los '
            'asientos vendidos o retenidos ni dejar fuera asientos ya '
            'asignados, y solo se editan vuelos programados que no hayan '
            'salido.';
      case AdminContext.cancelarVuelo:
      case AdminContext.reprogramarVuelo:
        return 'Este vuelo ya no admite esta acción (está cancelado o ya '
            'salió). Actualiza la lista.';
      case _:
        return null;
    }
  }
  return null;
}

String? _counterMessage(ProblemDetails error, AdminContext context) {
  switch (context) {
    case AdminContext.checkinReserva:
      if (error.code == 'CHECK_IN_NOT_AVAILABLE') {
        return 'El check-in solo se abre 48 horas antes de la salida (y se '
            'cierra al salir el vuelo). Intenta dentro de esa ventana.';
      }
      if (error.code == 'FLIGHT_ALREADY_DEPARTED') {
        return 'El vuelo de esta reserva ya salió: no se puede hacer check-in.';
      }
      if (error.code == 'CHECK_IN_FAILED') {
        return 'No se pudo asignar un asiento (cabina llena o asiento '
            'ocupado). Intenta de nuevo.';
      }
      if (error.status == 409) {
        return 'El check-in no está disponible ahora: fuera de la ventana de '
            '48 horas antes de la salida, o la reserva no está confirmada.';
      }
      if (error.status == 404) return 'No existe esta reserva.';
      return null;
    case AdminContext.cotizarReserva:
    case AdminContext.cancelarReserva:
      if (error.code == 'CUTOFF_PASSED') {
        return 'La cancelación ya está cerrada para esta reserva (pasó el '
            'plazo antes de la salida).';
      }
      if (error.code == 'FLIGHT_ALREADY_DEPARTED') {
        return 'El vuelo de esta reserva ya salió: no se puede cancelar.';
      }
      if (error.code == 'QUOTE_EXPIRED') {
        return 'La cotización venció. Cotiza de nuevo antes de cancelar.';
      }
      if (error.status == 409) {
        return 'Esta reserva ya no se puede cancelar (ya está cancelada o '
            'fuera de plazo). Actualiza la lista.';
      }
      if (error.status == 404) return 'No existe esta reserva.';
      return null;
    case AdminContext.reintentarWebhook:
      if (error.status == 409) {
        return 'Esta entrega ya fue confirmada por el receptor: no se vuelve '
            'a enviar.';
      }
      if (error.status == 404) {
        return 'Esta entrega ya no existe. Actualiza la lista.';
      }
      return null;
    case AdminContext.exportarConciliacion:
    case AdminContext.exportarReservas:
      if (error.status == 400) {
        return 'Algún filtro no es válido (las fechas van como AAAA-MM-DD). '
            'Revísalos e intenta de nuevo.';
      }
      return null;
    case AdminContext.estadoVuelo:
      if (error.code == 'INVALID_STATUS_TRANSITION') {
        return 'Ese cambio de estado no es válido desde el estado actual del '
            'vuelo (por ejemplo, un vuelo que ya salió no vuelve a '
            'programado).';
      }
      if (error.status == 400) {
        return 'Un vuelo retrasado necesita la salida estimada. Revisa los '
            'datos del formulario.';
      }
      if (error.status == 404) return 'No existe este vuelo para esa fecha.';
      if (error.status == 409) {
        return 'Ese cambio de estado no es válido desde el estado actual del '
            'vuelo.';
      }
      return null;
    case _:
      return null;
  }
}
