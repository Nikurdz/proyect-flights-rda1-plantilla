import 'dart:async';

/// Estado del aviso de "servidor despertando" (la API en Azure escala a cero).
class WakeUpStatus {
  const WakeUpStatus({this.isWakingUp = false, this.elapsedSeconds = 0});

  final bool isWakingUp;
  final int elapsedSeconds;
}

/// Vigila las peticiones en curso: si una pasa de [threshold] sin respuesta,
/// avisa y cuenta los segundos hasta que termina (como `client.ts`).
class WakeUpMonitor {
  WakeUpMonitor({
    required this.onChange,
    this.threshold = const Duration(seconds: 4),
  });

  final void Function(WakeUpStatus status) onChange;
  final Duration threshold;

  final Map<int, Timer> _timers = {};
  final Set<int> _slow = {};
  Timer? _ticker;
  var _elapsed = 0;

  /// Empieza a vigilar la petición [id].
  void begin(int id) {
    _timers[id] = Timer(threshold, () {
      _timers.remove(id);
      _slow.add(id);
      if (_ticker == null) {
        _elapsed = threshold.inSeconds + 1;
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
          _elapsed += 1;
          onChange(WakeUpStatus(isWakingUp: true, elapsedSeconds: _elapsed));
        });
      }
      onChange(WakeUpStatus(isWakingUp: true, elapsedSeconds: _elapsed));
    });
  }

  /// La petición [id] terminó (bien o mal).
  void end(int id) {
    _timers.remove(id)?.cancel();
    if (_slow.remove(id) && _slow.isEmpty) {
      _ticker?.cancel();
      _ticker = null;
      _elapsed = 0;
      onChange(const WakeUpStatus());
    }
  }

  /// Cancela todo (al cerrar el proveedor).
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _slow.clear();
    _ticker?.cancel();
    _ticker = null;
  }
}
