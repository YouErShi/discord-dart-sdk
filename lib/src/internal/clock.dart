abstract interface class Clock {
  Duration get monotonicNow;
  DateTime get wallNow;
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  Duration get monotonicNow =>
      Duration(microseconds: DateTime.now().microsecondsSinceEpoch);

  @override
  DateTime get wallNow => DateTime.now().toUtc();
}
