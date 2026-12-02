import 'dart:async';

abstract interface class TimerFactory {
  Timer schedule(Duration delay, void Function() callback);
  Timer periodic(Duration interval, void Function(Timer timer) callback);
  void cancel(Timer timer);
}

class SystemTimerFactory implements TimerFactory {
  const SystemTimerFactory();

  @override
  Timer schedule(Duration delay, void Function() callback) =>
      Timer(delay, callback);

  @override
  Timer periodic(Duration interval, void Function(Timer timer) callback) =>
      Timer.periodic(interval, callback);

  @override
  void cancel(Timer timer) => timer.cancel();
}
