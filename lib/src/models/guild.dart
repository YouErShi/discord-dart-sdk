import '../exceptions/serialization_exception.dart';
import 'model_json.dart';
import 'snowflake.dart';

class Guild {
  Guild({
    required this.id,
    this.name,
    this.iconHash,
    this.ownerId,
    this.memberCount,
    List<String> features = const [],
    this.unavailable,
    Map<String, Object?> extraFields = const {},
  })  : features = List<String>.unmodifiable(List.of(features)),
        extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final SnowflakeId id;
  final String? name;
  final String? iconHash;
  final SnowflakeId? ownerId;
  final int? memberCount;
  final List<String> features;
  final bool? unavailable;
  final Map<String, Object?> extraFields;

  factory Guild.fromJson(Object? value) {
    final json = jsonMap(value, 'Guild');
    const known = {
      'id',
      'name',
      'icon',
      'owner_id',
      'approximate_member_count',
      'features',
      'unavailable',
      'member_count',
    };
    final owner = nullableValue<String>(json, 'owner_id', 'Guild');
    final memberCount =
        nullableInt(json, 'approximate_member_count', 'Guild') ??
            nullableInt(json, 'member_count', 'Guild');
    final rawFeatures = json['features'];
    if (json.containsKey('features') &&
        (rawFeatures is! List || rawFeatures.any((item) => item is! String))) {
      throw const DiscordSerializationException(
        'Guild.features has an invalid type',
      );
    }
    return Guild(
      id: SnowflakeId.fromJson(json['id']),
      name: nullableString(json, 'name', 'Guild'),
      iconHash: nullableString(json, 'icon', 'Guild'),
      ownerId: owner == null ? null : SnowflakeId(owner),
      memberCount: memberCount,
      features: rawFeatures is List
          ? List<String>.unmodifiable(rawFeatures.cast<String>())
          : const [],
      unavailable: nullableBool(json, 'unavailable', 'Guild'),
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{'id': id.toJson()};
    if (name != null) json['name'] = name;
    if (iconHash != null) json['icon'] = iconHash;
    if (ownerId != null) json['owner_id'] = ownerId!.toJson();
    if (memberCount != null) json['approximate_member_count'] = memberCount;
    json['features'] = List<String>.unmodifiable(features);
    if (unavailable != null) json['unavailable'] = unavailable;
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() => 'Guild(id: $id)';
}
