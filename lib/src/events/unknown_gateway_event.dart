import 'dart:collection';

class UnknownGatewayEvent {
  UnknownGatewayEvent({
    required this.eventName,
    required this.sequence,
    required Object? rawData,
  }) : rawData = clone(rawData);

  final String eventName;
  final int? sequence;
  final Object? rawData;

  static Object? clone(Object? value) {
    if (value is Map) {
      final copy = <String, Object?>{};
      for (final entry in value.entries) {
        if (entry.key is String) {
          copy[entry.key as String] = clone(entry.value);
        }
      }
      return UnmodifiableMapView(copy);
    }
    if (value is List) {
      return List<Object?>.unmodifiable(value.map(clone));
    }
    return value;
  }
}
