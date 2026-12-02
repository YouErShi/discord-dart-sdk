import 'dart:math';

abstract interface class RandomSource {
  double nextDouble();
}

class SystemRandomSource implements RandomSource {
  SystemRandomSource([Random? random]) : _random = random ?? Random.secure();
  final Random _random;

  @override
  double nextDouble() => _random.nextDouble();
}
