import 'dart:async';

import '../internal/clock.dart';
import '../internal/random_source.dart';
import '../internal/timer_factory.dart';

class GatewayHeartbeat {
  GatewayHeartbeat({
    required this.interval,
    required Clock clock,
    required TimerFactory timers,
    required RandomSource random,
  })  : _clock = clock,
        _timers = timers,
        _random = random;

  final Duration interval;
  final Clock _clock;
  final TimerFactory _timers;
  final RandomSource _random;
  bool ackPending = false;
  Duration? lastAckAt;
  Timer? _timer;

  Duration get firstDelay => Duration(
        microseconds: (interval.inMicroseconds * _random.nextDouble()).round(),
      );

  void start(void Function() onBeat) {
    _timer = _timers.schedule(firstDelay, () {
      onBeat();
      _timer = _timers.periodic(interval, (_) => onBeat());
    });
  }

  void acknowledged() {
    ackPending = false;
    lastAckAt = _clock.monotonicNow;
  }

  void markSent() => ackPending = true;

  void cancel() {
    if (_timer != null) {
      _timers.cancel(_timer!);
    }
  }
}
