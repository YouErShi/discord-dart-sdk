import 'dart:math';

class GatewayReconnectPolicy {
  GatewayReconnectPolicy({
    this.initialDelay = const Duration(seconds: 1),
    this.maximumDelay = const Duration(seconds: 30),
  });

  final Duration initialDelay;
  final Duration maximumDelay;

  Duration delayFor(int attempt, Random random) {
    final exponent = (1 << attempt.clamp(0, 8)) * initialDelay.inMilliseconds;
    final capped = min(exponent, maximumDelay.inMilliseconds);
    final jittered = random.nextInt(capped + 1);
    return Duration(milliseconds: jittered);
  }
}
