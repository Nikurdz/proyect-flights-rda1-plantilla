import 'package:ram_alliance_app/core/time/day_math.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_draft.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_rules.dart';

/// Lo que dice la oferta sobre el viaje: las reglas que dependen de él.
class PassengerRulesContext {
  const PassengerRulesContext({
    required this.firstFlightDay,
    required this.lastFlightDay,
    required this.international,
    required this.today,
  });

  /// Día UTC del primer vuelo: la edad se mide ahí.
  final String firstFlightDay;

  /// Día UTC del último vuelo: el tipo debe seguir valiendo y el documento
  /// debe vencer después.
  final String lastFlightDay;

  /// Algún tramo cruza una frontera: el vencimiento del documento es obligatorio.
  final bool international;

  /// Hoy en Ecuador (AAAA-MM-DD).
  final String today;
}

/// Clave de error de un campo de un pasajero.
String passengerKey(int index, String field) => 'pasajeros.$index.$field';

const contactEmailKey = 'contacto.correo';
const contactPhoneKey = 'contacto.telefono';

final _email = RegExp(
  r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
);

/// Quita espacios, guiones, puntos y paréntesis del teléfono antes de validar.
String cleanPhone(String value) => value.replaceAll(RegExp(r'[\s\-().]'), '');

/// Error del correo de contacto, o `null`.
String? validateEmail(String value) => _email.hasMatch(value.trim())
    ? null
    : 'Ingresa un correo electrónico válido';

/// Error del teléfono de contacto (formato internacional), o `null`.
String? validatePhone(String value) {
  final phone = cleanPhone(value);
  if (phone.length < 8) {
    return 'Ingresa un teléfono con código de país, por ejemplo +593 99 123 4567.';
  }
  if (!RegExp(r'^\+[1-9]\d{6,14}$').hasMatch(phone)) {
    return 'Empieza con "+" y el código de país, por ejemplo +593 99 123 4567.';
  }
  return null;
}

/// Valida a todos los pasajeros y el contacto. Devuelve un mapa clave -> mensaje
/// (vacío si todo está bien). Primero van los errores de cada campo y luego los
/// cruzados (edad, cédula, repetidos, infantes), que no pisan a los primeros.
Map<String, String> validatePassengerForm(
  PassengerRulesContext context,
  List<PassengerDraft> passengers, {
  required String correo,
  required String telefono,
}) {
  final errors = <String, String>{};
  void put(String key, String message) =>
      errors.putIfAbsent(key, () => message);

  // 1. Campos sueltos.
  for (var i = 0; i < passengers.length; i++) {
    final p = passengers[i];
    if (p.nombres.trim().length < 2) {
      put(passengerKey(i, 'nombres'), 'Ingresa al menos 2 letras');
    }
    if (p.apellidos.trim().length < 2) {
      put(passengerKey(i, 'apellidos'), 'Ingresa al menos 2 letras');
    }
    if (p.fechaNacimiento.length < 10) {
      put(
        passengerKey(i, 'fechaNacimiento'),
        'Ingresa la fecha de nacimiento.',
      );
    }
    if (p.nacionalidad.length < 2) {
      put(passengerKey(i, 'nacionalidad'), 'Selecciona la nacionalidad');
    }
    if (p.docNumero.trim().length < 4) {
      put(passengerKey(i, 'documento.numero'), 'Mínimo 4 caracteres');
    }
  }
  final emailError = validateEmail(correo);
  if (emailError != null) put(contactEmailKey, emailError);
  final phoneError = validatePhone(telefono);
  if (phoneError != null) put(contactPhoneKey, phoneError);

  // 2. Reglas que cruzan campos, personas y viaje.
  final adults = {
    for (final p in passengers)
      if (p.tipo == PassengerType.adult) p.id,
  };
  final seenDocuments = <String>{};
  final seenPeople = <String>{};
  final infantsPerAdult = <String, int>{};

  for (var i = 0; i < passengers.length; i++) {
    final p = passengers[i];
    final birth = p.fechaNacimiento;
    if (birth.length >= 10) {
      if (!isRealCalendarDate(birth)) {
        put(
          passengerKey(i, 'fechaNacimiento'),
          'Ingresa una fecha de nacimiento válida.',
        );
      } else if (isFutureDate(birth, context.today)) {
        put(
          passengerKey(i, 'fechaNacimiento'),
          'La fecha de nacimiento no puede ser futura.',
        );
      } else if (isOlderThanMax(birth, context.today)) {
        put(
          passengerKey(i, 'fechaNacimiento'),
          'Revisa la fecha de nacimiento (más de 120 años).',
        );
      } else {
        final ageFirst = ageAtDate(birth, context.firstFlightDay);
        final ageLast = ageAtDate(birth, context.lastFlightDay);
        if (expectedTypeForAge(ageFirst) != p.tipo) {
          put(
            passengerKey(i, 'fechaNacimiento'),
            '${ageRangeMessage(p.tipo)}. Con esta fecha tendrá $ageFirst años.',
          );
        } else if (expectedTypeForAge(ageLast) != p.tipo) {
          put(
            passengerKey(i, 'fechaNacimiento'),
            'El tipo cambia antes del último vuelo: ese día tendrá $ageLast años '
            'y ya no será ${ageRangeMessage(p.tipo, 'en todo el viaje')}.',
          );
        }
      }
    }

    final number = p.docNumero.trim();
    if (p.docTipo == 'NATIONAL_ID' &&
        p.nacionalidad.toUpperCase() == 'EC' &&
        number.length >= 4 &&
        !isValidEcuadorCedula(number)) {
      put(
        passengerKey(i, 'documento.numero'),
        'La cédula no es válida: revisa los 10 dígitos y el dígito verificador.',
      );
    }

    final expiry = p.docVencimiento;
    if (expiry.isEmpty) {
      if (context.international) {
        put(
          passengerKey(i, 'documento.vencimiento'),
          'Ingresa el vencimiento del documento: el viaje cruza fronteras.',
        );
      }
    } else if (!isRealCalendarDate(expiry)) {
      put(
        passengerKey(i, 'documento.vencimiento'),
        'Ingresa una fecha de vencimiento válida.',
      );
    } else if (!expiresAfterLastFlight(expiry, context.lastFlightDay)) {
      put(
        passengerKey(i, 'documento.vencimiento'),
        'El documento debe vencer después del último vuelo del viaje.',
      );
    }

    if (number.length >= 4) {
      final key = normalizeDocumentNumber(number);
      if (!seenDocuments.add(key)) {
        put(
          passengerKey(i, 'documento.numero'),
          'Este documento ya está en otro pasajero de la reserva.',
        );
      }
    }
    if (p.nombres.trim().length >= 2 &&
        p.apellidos.trim().length >= 2 &&
        birth.length >= 10) {
      final key =
          '${normalizePersonName(p.nombres)}|${normalizePersonName(p.apellidos)}|$birth';
      if (!seenPeople.add(key)) {
        put(
          passengerKey(i, 'nombres'),
          'Esta persona ya aparece en la reserva (mismo nombre y fecha de nacimiento).',
        );
      }
    }

    if (p.tipo == PassengerType.infant) {
      final adult = p.asociadoA;
      if (adult == null || !adults.contains(adult)) {
        put(
          passengerKey(i, 'asociadoA'),
          'Elige el adulto con el que viaja el infante.',
        );
      } else {
        final count = (infantsPerAdult[adult] ?? 0) + 1;
        infantsPerAdult[adult] = count;
        if (count > 1) {
          put(
            passengerKey(i, 'asociadoA'),
            'Un adulto puede llevar como máximo un infante: elige otro adulto.',
          );
        }
      }
    }
  }
  return errors;
}

/// Rango de fecha de nacimiento que acepta el calendario de [type].
({String min, String max}) birthRangeFor(
  PassengerType type,
  PassengerRulesContext context,
) => birthDateRange(type, context.firstFlightDay, context.today);

/// La fecha mínima de vencimiento del documento: el día siguiente al último vuelo.
String minDocumentExpiry(PassengerRulesContext context) =>
    addDaysToDate(context.lastFlightDay, 1);
