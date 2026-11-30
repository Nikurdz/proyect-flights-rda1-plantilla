// Texto largo en varias líneas: las cadenas adyacentes son a propósito.
// ignore_for_file: no_adjacent_strings_in_list

import 'package:ram_alliance_app/features/legal/legal_blocks.dart';

/// Textos de las páginas legales y de ayuda: el mismo contenido que
/// `frontend/src/features/legal/*.tsx`.

const transparencyDoc = LegalDocument(
  title: 'Transparencia',
  path: '/transparencia',
  intro:
      'Cómo se forma el precio que ves, qué incluye cada tarifa y qué puedes '
      'esperar de tu compra, explicado sin letra pequeña.',
  blocks: [
    LegalNotice(),
    LegalH2('1. Cómo se calcula el precio', id: 'precio'),
    LegalP(
      'El total que pagas se compone de tres partes, siempre en dólares '
      'estadounidenses (USD):',
    ),
    LegalUl([
      '**Tarifa base:** el precio del vuelo para un adulto en el día elegido. '
          'Varía según la ruta y el día de la semana.',
      '**Familia tarifaria:** BASIC, LIGHT o FULL. Cada una aplica un factor '
          'sobre la tarifa base (ver tabla más abajo).',
      '**Impuestos y cargos:** se calculan sobre la tarifa y se muestran '
          'siempre separados antes de pagar.',
    ]),
    LegalP(
      'El importe se calcula por pasajero según su edad en la fecha del '
      'primer vuelo y se muestra desglosado en el resumen de tu reserva. No '
      'hay cargos ocultos: el total del resumen es lo que se cobra.',
    ),
    LegalH3('Pasajeros y edades'),
    LegalTable(
      headers: ['Tipo', 'Edad al primer vuelo', 'Factor sobre la tarifa'],
      rows: [
        ['Adulto', '18 años o más', '100 %'],
        ['Joven', '12 a 17 años', '100 %'],
        ['Niño', '2 a 11 años', '75 %'],
        ['Infante (sin asiento)', 'Menos de 2 años', '10 %'],
      ],
    ),
    LegalP(
      'Cada infante viaja en brazos de un adulto: no puede haber más '
      'infantes que adultos en una reserva. Los porcentajes y las bandas de '
      'edad son valores provisionales del prototipo.',
    ),
    LegalH2('2. Qué incluye cada familia tarifaria', id: 'familias'),
    LegalTable(
      headers: ['Condición', 'BASIC', 'LIGHT', 'FULL'],
      flex: [3, 2, 2, 2],
      rows: [
        ['Factor sobre la tarifa base', '1,00', '1,15', '1,35'],
        ['Equipaje de mano', 'No incluido', '10 kg', '10 kg'],
        ['Equipaje de bodega', 'No incluido', 'No incluido', '1 pieza'],
        ['Cambios de fecha', 'No permitidos', 'No permitidos', 'Permitidos'],
        ['Reembolso', 'No reembolsable', 'No reembolsable', 'Reembolsable'],
        ['Selección de asiento', 'No incluida', 'No incluida', 'Incluida'],
      ],
    ),
    LegalP(
      'La familia se elige por tramo antes de pagar y queda registrada en tu '
      'orden.',
    ),
    LegalH2('3. Tiempo de reserva y cambios de precio', id: 'reserva'),
    LegalUl([
      'Al armar tu reserva, retenemos los asientos durante **15 minutos** '
          'mientras completas tus datos. Verás una cuenta regresiva.',
      'Antes de cobrar volvemos a verificar precio y disponibilidad. Si el '
          'precio cambió, te mostramos el valor anterior y el nuevo, y no se '
          'cobra nada hasta que lo aceptes.',
      'Si el tiempo termina, la reserva se libera y debes buscar de nuevo. '
          'No se genera ningún cobro.',
    ]),
    LegalH2('4. Pagos', id: 'pago'),
    LegalUl([
      'Este sitio usa una pasarela de pago **simulada**. No ingreses datos '
          'reales de tu tarjeta: no se cobra ni se procesa dinero.',
      'Si un pago es rechazado, tu reserva sigue vigente el tiempo restante '
          'y puedes intentar con otro medio.',
      'Si el pago se aprueba pero el boleto no puede emitirse, la '
          'autorización se libera y no se te cobra.',
      'Reintentar un pago no genera un segundo cobro ni una segunda orden.',
    ]),
    LegalH2('5. Cambios, cancelaciones y reembolsos', id: 'cambios'),
    LegalP(
      'Las condiciones dependen de la familia tarifaria (ver tabla). En esta '
      'versión del prototipo los cambios, cancelaciones y reembolsos **aún no '
      'se pueden gestionar en línea**; la función estará disponible en una '
      'próxima etapa del proyecto.',
    ),
    LegalH2('6. Dónde ver y recuperar tu viaje', id: 'contacto-transparencia'),
    LegalP(
      'Con una cuenta, tus viajes aparecen en «Mis viajes». Sin cuenta, '
      'puedes recuperarlos en [Gestionar viaje](/recuperar-orden) con el '
      'número de orden o el código de reserva y un apellido de los '
      'pasajeros.',
    ),
    LegalP(
      'Más información: [Condiciones de transporte](/condiciones-transporte), '
      '[Términos de uso](/terminos), [Política de privacidad](/privacidad) y '
      '[Ayuda](/ayuda).',
    ),
  ],
);

const transportConditionsDoc = LegalDocument(
  title: 'Condiciones de transporte',
  path: '/condiciones-transporte',
  intro:
      'Reglas del contrato de transporte aéreo de los vuelos que se venden '
      'en RAM Alliance.',
  blocks: [
    LegalNotice(),
    LegalH2('1. Alcance'),
    LegalP(
      'Estas condiciones se aplican a los vuelos directos, en clase '
      'económica, vendidos en este sitio. Cada vuelo es operado por la '
      'aerolínea que aparece en el itinerario (aerolínea operadora).',
    ),
    LegalH2('2. Documentos de viaje'),
    LegalUl([
      'Cada pasajero debe viajar con el documento (pasaporte o documento '
          'nacional de identidad) que registró en la compra, válido durante '
          'todo el viaje.',
      'Es responsabilidad del pasajero cumplir los requisitos migratorios, '
          'sanitarios y de visado del país de destino y de tránsito.',
      'Los nombres deben coincidir exactamente con el documento. Corregirlos '
          'puede tener costo o no ser posible.',
    ]),
    LegalH2('3. Pasajeros menores'),
    LegalUl([
      'Infante: menos de 2 años a la fecha del primer vuelo; viaja en brazos '
          'de un adulto, sin asiento propio.',
      'Niño: de 2 a 11 años. Joven: de 12 a 17 años.',
      'La edad se evalúa en la fecha del primer vuelo del viaje. Los menores '
          'deben cumplir los requisitos de viaje de cada país.',
    ]),
    LegalH2('4. Equipaje'),
    LegalP(
      'El equipaje permitido depende de la familia tarifaria contratada: '
      'BASIC sin equipaje incluido, LIGHT con 10 kg de mano, FULL con 10 kg '
      'de mano y una pieza de bodega. Consulta la tabla en '
      '[Transparencia](/transparencia#familias). El equipaje adicional se '
      'podrá contratar cuando esa función esté disponible.',
    ),
    LegalH2('5. Presentación en el aeropuerto'),
    LegalUl([
      'Vuelos nacionales o regionales: presentarse al menos 2 horas antes de '
          'la salida.',
      'Vuelos intercontinentales: presentarse al menos 3 horas antes.',
      'El embarque se cierra antes de la hora de salida; quien llegue tarde '
          'puede perder su vuelo sin derecho a reembolso.',
    ]),
    LegalH2('6. Cambios, cancelaciones y reembolsos'),
    LegalP(
      'Dependen de la familia tarifaria. BASIC y LIGHT no admiten cambios ni '
      'reembolsos; FULL permite cambios y es reembolsable. En esta versión '
      'estas gestiones no están disponibles en línea.',
    ),
    LegalH2('7. Cambios y cancelaciones por parte de la aerolínea'),
    LegalP(
      'Los horarios pueden cambiar. Si la aerolínea cancela o modifica de '
      'forma significativa un vuelo, el pasajero podrá aceptar una '
      'alternativa o solicitar el reembolso del tramo no utilizado, según la '
      'normativa aplicable.',
    ),
    LegalH2('8. Responsabilidad del transportista'),
    LegalP(
      'La responsabilidad por daños, retrasos y equipaje se rige por el '
      'Convenio de Montreal de 1999 y la normativa aeronáutica de los países '
      'involucrados, en lo que corresponda.',
    ),
    LegalH2('9. Aceptación'),
    LegalP(
      'Para comprar debes aceptar estas condiciones y los [Términos de '
      'uso](/terminos). Se registra la versión aceptada junto con tu orden.',
    ),
  ],
);

const termsDoc = LegalDocument(
  title: 'Términos de uso',
  path: '/terminos',
  intro:
      'Reglas para usar este sitio, crear una cuenta y comprar vuelos a '
      'través de RAM Alliance.',
  blocks: [
    LegalNotice(),
    LegalH2('1. Quiénes somos y qué ofrecemos'),
    LegalP(
      'RAM Alliance es una plataforma de venta de vuelos directos. Permite '
      'buscar itinerarios, comparar familias tarifarias, reservar asientos '
      'temporalmente, pagar y gestionar el viaje comprado. El sitio opera '
      'únicamente en dólares estadounidenses (USD).',
    ),
    LegalH2('2. Aceptación'),
    LegalP(
      'Al usar el sitio, crear una cuenta o comprar, aceptas estos términos, '
      'la [Política de privacidad](/privacidad) y las [Condiciones de '
      'transporte](/condiciones-transporte). Si no estás de acuerdo, no uses '
      'el servicio.',
    ),
    LegalH2('3. Cuenta de usuario'),
    LegalUl([
      'Puedes comprar como invitado o con una cuenta gratuita.',
      'Debes ser mayor de edad y dar datos verdaderos. La contraseña tiene '
          'al menos 10 caracteres, con una letra y un número.',
      'Eres responsable de mantener tu contraseña en secreto y de la '
          'actividad de tu cuenta.',
      'Tras varios intentos fallidos de inicio de sesión, la cuenta se '
          'bloquea unos minutos por seguridad.',
      'La verificación de correo confirma que la dirección es tuya; en esta '
          'versión no condiciona el uso de la cuenta.',
    ]),
    LegalH2('4. Reservas y compra'),
    LegalUl([
      'Una reserva retiene los asientos 15 minutos. Pasado ese tiempo se '
          'libera sin costo.',
      'El precio puede cambiar hasta el momento del pago; te lo mostramos y '
          'debes aceptarlo antes de continuar.',
      'Los datos de cada pasajero (nombre, documento, fecha de nacimiento) '
          'deben coincidir con su documento de viaje. Un error puede impedir '
          'el viaje.',
      'La compra se confirma cuando recibes el número de orden, el código de '
          'reserva (PNR) y los billetes electrónicos.',
      'Las reglas por familia tarifaria (equipaje, cambios, reembolsos) '
          'están en [Transparencia](/transparencia#familias).',
    ]),
    LegalH2('5. Pagos simulados'),
    LegalP(
      'Mientras el proyecto sea un prototipo, los pagos se simulan. No '
      'ingreses datos reales de tarjetas. Ninguna compra realizada aquí '
      'genera un derecho de transporte real ni un cobro.',
    ),
    LegalH2('6. Uso aceptable'),
    LegalUl([
      'No intentes acceder a información de otras personas ni sobrecargar el '
          'servicio.',
      'No uses el sitio para fines ilícitos ni para reservar asientos sin '
          'intención de viajar.',
      'Podemos limitar o bloquear el acceso ante un uso indebido.',
    ]),
    LegalH2('7. Responsabilidad'),
    LegalP(
      'Hacemos lo posible por mantener el servicio disponible y la '
      'información exacta, pero no garantizamos que esté libre de '
      'interrupciones o errores. Los horarios mostrados son referenciales y '
      'pueden variar.',
    ),
    LegalH2('8. Cambios a estos términos'),
    LegalP(
      'Podemos actualizar estos términos. Cada versión tiene un '
      'identificador y, al comprar, se registra la versión que aceptaste.',
    ),
    LegalH2('9. Contacto'),
    LegalP(
      'Para dudas sobre estos términos, escribe a través de la sección '
      '[Ayuda](/ayuda#contacto).',
    ),
  ],
);

const privacyDoc = LegalDocument(
  title: 'Política de privacidad',
  path: '/privacidad',
  intro:
      'Qué datos personales tratamos, para qué, cómo los protegemos y qué '
      'derechos tienes sobre ellos.',
  blocks: [
    LegalNotice(),
    LegalH2('1. Datos que recopilamos'),
    LegalTable(
      headers: ['Cuándo', 'Datos'],
      flex: [1, 3],
      rows: [
        [
          'Al crear una cuenta',
          'Correo, contraseña (guardada solo como huella cifrada '
              'irreversible), nombres, apellidos, fecha de nacimiento, '
              'teléfono opcional y la versión de los términos aceptada.',
        ],
        [
          'Al comprar',
          'Por pasajero: nombres, apellidos, fecha de nacimiento, género, '
              'nacionalidad y documento de viaje. Contacto del comprador '
              '(correo y teléfono) y datos de facturación.',
        ],
        [
          'Al pagar',
          'Solo la marca de la tarjeta y sus últimos cuatro dígitos. '
              '**Nunca guardamos el número completo ni el código de '
              'seguridad.**',
        ],
        [
          'Al usar el sitio',
          'Un identificador técnico de cada solicitud para diagnosticar '
              'errores, y los datos mínimos de la sesión.',
        ],
      ],
    ),
    LegalH2('2. Para qué los usamos'),
    LegalUl([
      'Emitir y gestionar tus reservas, billetes y órdenes.',
      'Enviarte mensajes de servicio: confirmación de compra, avisos de '
          'seguridad de la cuenta y verificación de correo.',
      'Prevenir fraude y abusos (por ejemplo, limitar intentos repetidos).',
      'Cumplir obligaciones legales y atender tus solicitudes.',
    ]),
    LegalP(
      'No vendemos tus datos. El consentimiento para comunicaciones '
      'comerciales es opcional, está desactivado de forma predeterminada y '
      'puedes cambiarlo cuando quieras en [Mi cuenta](/mi-cuenta).',
    ),
    LegalH2('3. Cómo los protegemos'),
    LegalUl([
      'Los datos de pasajeros, contacto y facturación se guardan **cifrados** '
          'en la base de datos.',
      'Las contraseñas se almacenan con un algoritmo de derivación de '
          'claves; no se pueden leer.',
      'Cada persona solo puede ver sus propias órdenes. Un invitado recupera '
          'su viaje con el número de orden o el código de reserva *y* un '
          'apellido de los pasajeros; esa vista no muestra el contacto del '
          'comprador.',
      'El personal administrativo autorizado puede consultar órdenes para '
          'soporte, mediante una cuenta con permisos especiales.',
      'La comunicación con el servidor viaja cifrada (HTTPS).',
    ]),
    LegalH2('4. Con quién se comparten'),
    LegalP(
      'Los datos necesarios para el viaje se comparten con la aerolínea que '
      'opera el vuelo y con el proveedor de pagos. En este prototipo el '
      'proveedor de pagos y el envío de correos son simulados, por lo que '
      'ningún dato sale a terceros reales.',
    ),
    LegalH2('5. Cuánto tiempo los conservamos'),
    LegalP(
      'Conservamos las órdenes mientras sean necesarias para el servicio y '
      'las obligaciones legales. Las reservas no pagadas se liberan al '
      'vencer su tiempo de retención.',
    ),
    LegalH2('6. Tus derechos'),
    LegalP(
      'Puedes pedir acceso, rectificación, eliminación o limitación del uso '
      'de tus datos, y retirar tu consentimiento de marketing. Solicítalo '
      'desde [Ayuda](/ayuda#contacto) indicando el correo de tu cuenta.',
    ),
    LegalH2('7. Cookies y almacenamiento local'),
    LegalP(
      'Usamos únicamente almacenamiento de sesión del navegador para '
      'mantener tu sesión y tu última orden mientras la pestaña está '
      'abierta. No usamos cookies publicitarias ni de seguimiento.',
    ),
    LegalH2('8. Cambios'),
    LegalP(
      'Si actualizamos esta política, cambiaremos la versión y la fecha de '
      'esta página.',
    ),
  ],
);

const _helpTopics = <(String, String)>[
  ('buscar', 'Buscar un vuelo'),
  ('pagar', 'Reservar y pagar'),
  ('cambiar', 'Cambiar o cancelar'),
  ('recuperar', 'Recuperar una reserva'),
  ('verificar', 'Verificar un billete'),
  ('cuenta', 'Mi cuenta'),
  ('contacto', 'Contacto'),
];

const helpDoc = LegalDocument(
  title: 'Ayuda',
  path: '/ayuda',
  intro:
      'Respuestas a las dudas más comunes, ordenadas por lo que quieres '
      'hacer.',
  blocks: [
    LegalTopicNav(_helpTopics),
    LegalH2('Buscar un vuelo', id: 'buscar'),
    LegalFaq(
      '¿No encuentro vuelos para mi ruta o fecha?',
      'Vendemos vuelos directos en clase económica, con salida desde mañana '
          'en adelante. Prueba otro día cercano (en los resultados ves los '
          'precios de los días vecinos) o cambia la ciudad de salida o de '
          'llegada.',
    ),
    LegalFaq(
      '¿Cuántos pasajeros puedo reservar?',
      'Hasta 9 por reserva. Los bebés (menores de 2 años) viajan en brazos de '
          'un adulto, así que no puede haber más bebés que adultos. Los '
          'jóvenes de 12 a 17 años pagan tarifa de adulto y viajan con '
          'asiento propio.',
    ),
    LegalFaq(
      '¿Qué diferencia hay entre las tarifas Basic, Light y Full?',
      'Cambian el equipaje incluido, los cambios de fecha y el reembolso. Al '
          'elegir un vuelo ves las tres lado a lado, con el total de tu '
          'grupo. Más detalle en [Transparencia](/transparencia).',
    ),
    LegalFaq(
      '¿En qué moneda se paga?',
      'Todos los precios están en dólares estadounidenses (USD) e incluyen '
          'impuestos.',
    ),
    LegalH2('Reservar y pagar', id: 'pagar'),
    LegalFaq(
      '¿Necesito una cuenta para comprar?',
      'No. Puedes comprar como invitado y recuperar tu viaje después con el '
          'código de reserva y un apellido. Con una cuenta gratuita ves todos '
          'tus viajes en un solo lugar. [Crear cuenta](/registro).',
    ),
    LegalFaq(
      '¿Cuánto tiempo tengo para completar la compra?',
      'Al armar tu reserva apartamos los asientos 15 minutos. Verás una '
          'cuenta regresiva en el resumen; si termina, vuelve a buscar el '
          'vuelo.',
    ),
    LegalFaq(
      '¿Por qué cambió el precio?',
      'Antes de cobrar verificamos de nuevo el precio y la disponibilidad. '
          'Si cambió, te mostramos el valor anterior y el nuevo, y solo se '
          'cobra si lo aceptas.',
    ),
    LegalFaq(
      'Mi pago fue rechazado, ¿pierdo la reserva?',
      'No. La reserva sigue vigente mientras te quede tiempo y puedes probar '
          'con otro medio de pago. Intentarlo de nuevo no genera cobros '
          'duplicados.',
    ),
    LegalFaq(
      '¿Mi tarjeta se cobra de verdad?',
      'No. Los pagos son de prueba y no se cobra nada. No escribas datos '
          'reales de tu tarjeta.',
    ),
    LegalH2('Cambiar o cancelar', id: 'cambiar'),
    LegalFaq(
      '¿Puedo cambiar o cancelar mi vuelo?',
      'Depende de la tarifa: Full permite cambios y reembolso; Basic y Light '
          'no. Por ahora estos trámites no se hacen desde la web. Mira las '
          'reglas completas en [Transparencia](/transparencia#cambios) y en '
          'las [Condiciones de transporte](/condiciones-transporte).',
    ),
    LegalFaq(
      '¿Cuándo recibo un reembolso?',
      'Si tu tarifa lo permite, el reembolso se hace al mismo medio de pago. '
          'Mientras se procesa, tu orden aparece como «Reembolso en curso» en '
          'Mis viajes.',
    ),
    LegalH2('Recuperar una reserva', id: 'recuperar'),
    LegalFaq(
      '¿Cómo recupero mi viaje si compré sin cuenta?',
      'En [Gestionar viaje](/recuperar-orden) escribe el número de orden '
          '(empieza con ORD-) o el código de reserva de 6 caracteres, y el '
          'apellido de uno de los pasajeros.',
    ),
    LegalFaq(
      '¿Dónde veo mi código de reserva?',
      'En la pantalla de confirmación y en el mensaje de confirmación que te '
          'enviamos. Si tienes cuenta, también en Mis viajes.',
    ),
    LegalFaq(
      'Compré como invitado y ahora tengo cuenta, ¿cómo uso mi viaje?',
      'Entra a Mis viajes y usa «Agrega tu viaje» con el código de reserva y '
          'un apellido. El viaje pasa a tu cuenta.',
    ),
    LegalH2('Verificar un billete', id: 'verificar'),
    LegalFaq(
      '¿Para qué sirve el código QR del billete?',
      'Al escanearlo se abre una página que confirma si el billete es '
          'auténtico y está emitido. No muestra nombres ni datos de contacto.',
    ),
    LegalFaq(
      'Dice que no pudo validar el billete, ¿qué hago?',
      'El código puede estar alterado o el billete ya no estar emitido (por '
          'ejemplo, si se canceló). Recupera tu viaje en [Gestionar '
          'viaje](/recuperar-orden) para ver su estado.',
    ),
    LegalH2('Mi cuenta', id: 'cuenta'),
    LegalFaq(
      '¿Por qué me piden la fecha de nacimiento al crear la cuenta?',
      'Para confirmar que eres mayor de 18 años, que es requisito de los '
          'términos de uso. Para comprar, cada pasajero también indica su '
          'fecha de nacimiento, porque define su tipo de tarifa.',
    ),
    LegalFaq(
      'No he verificado mi correo, ¿qué hago?',
      'Abre el mensaje que te enviamos al crear la cuenta y entra al enlace. '
          'Verificar el correo no es necesario para comprar. Si el enlace '
          'venció, escríbenos desde Contacto y pide uno nuevo.',
    ),
    LegalFaq(
      '¿Cómo corrijo mis datos o elimino mi cuenta?',
      'Escríbenos desde Contacto indicando qué quieres cambiar.',
    ),
    LegalH2('Contacto', id: 'contacto'),
    LegalP(
      'RAM Alliance es un proyecto académico y no tiene un centro de '
      'atención real. Para consultas escribe a '
      '**ayuda@ramalliance.example** (dirección de ejemplo). Indica siempre '
      'el número de orden o el código de reserva.',
    ),
    LegalH2('Documentos'),
    LegalUl([
      '[Transparencia de precios y tarifas](/transparencia)',
      '[Condiciones de transporte](/condiciones-transporte)',
      '[Términos de uso](/terminos)',
      '[Política de privacidad](/privacidad)',
    ]),
  ],
);

/// Las cinco páginas, en el orden de la navegación legal.
const legalDocuments = <LegalDocument>[
  transparencyDoc,
  transportConditionsDoc,
  termsDoc,
  privacyDoc,
  helpDoc,
];
