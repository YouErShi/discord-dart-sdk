import '../internal/clock.dart';
import '../internal/timer_factory.dart';

class RateLimitBucket {
  RateLimitBucket({
    required this.identity,
    required Clock clock,
    required TimerFactory timers,
  })  : _clock = clock,
        _timers = timers;

  String identity;
  final Clock _clock;
  final TimerFactory _timers;
  Duration? pauseUntil;
  Duration? resetAt;
  int? remaining;
  int? limit;
  bool inFlight = false;

  bool get isPaused {
    if (pauseUntil == null) return false;
    if (_clock.monotonicNow >= pauseUntil!) {
      pauseUntil = null;
      return false;
    }
    return true;
  }

  void pause(Duration duration) {
    final deadline = _clock.monotonicNow + duration;
    if (pauseUntil == null || deadline > pauseUntil!) {
      pauseUntil = deadline;
    }
  }

  void update({int? limit, int? remaining, Duration? resetAfter}) {
    if (limit != null) this.limit = limit;
    if (remaining != null) this.remaining = remaining;
    if (resetAfter != null) {
      resetAt = _clock.monotonicNow + resetAfter;
      if (remaining == 0) pause(resetAfter);
    }
  }

  void scheduleResume(Duration delay, void Function() callback) =>
      _timers.schedule(delay, callback);
}
