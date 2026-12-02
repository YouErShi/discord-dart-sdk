import 'model_json.dart';

class GatewayPayload {
  GatewayPayload({
    required this.op,
    this.data,
    this.sequence,
    this.eventName,
    Map<String, Object?> extraFields = const {},
    this.hasData = false,
  }) : extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final int op;
  final Object? data;
  final int? sequence;
  final String? eventName;
  final Map<String, Object?> extraFields;
  final bool hasData;

  factory GatewayPayload.fromJson(Object? value) {
    final json = jsonMap(value, 'GatewayPayload');
    const known = {'op', 'd', 's', 't'};
    return GatewayPayload(
      op: requiredValue<int>(json, 'op', 'GatewayPayload'),
      data: json.containsKey('d') ? cloneJson(json['d']) : null,
      sequence: nullableInt(json, 's', 'GatewayPayload'),
      eventName: nullableString(json, 't', 'GatewayPayload'),
      extraFields: unknownJsonFields(json, known),
      hasData: json.containsKey('d'),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{'op': op};
    if (hasData || data != null) json['d'] = cloneJson(data);
    if (sequence != null) json['s'] = sequence;
    if (eventName != null) json['t'] = eventName;
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() =>
      'GatewayPayload(op: $op, sequence: $sequence, eventName: $eventName)';
}
