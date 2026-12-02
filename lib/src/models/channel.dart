import 'model_json.dart';
import 'snowflake.dart';

class Channel {
  Channel({
    required this.id,
    required this.type,
    this.guildId,
    this.name,
    this.topic,
    this.position,
    this.parentId,
    this.lastMessageId,
    this.nsfw,
    this.rateLimitPerUser,
    Map<String, Object?> extraFields = const {},
  }) : extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final SnowflakeId id;
  final int type;
  final SnowflakeId? guildId;
  final String? name;
  final String? topic;
  final int? position;
  final SnowflakeId? parentId;
  final SnowflakeId? lastMessageId;
  final bool? nsfw;
  final int? rateLimitPerUser;
  final Map<String, Object?> extraFields;

  factory Channel.fromJson(Object? value) {
    final json = jsonMap(value, 'Channel');
    final guildId = nullableString(json, 'guild_id', 'Channel');
    final parentId = nullableString(json, 'parent_id', 'Channel');
    final lastMessageId = nullableString(json, 'last_message_id', 'Channel');
    const known = {
      'id',
      'type',
      'guild_id',
      'name',
      'topic',
      'position',
      'parent_id',
      'last_message_id',
      'nsfw',
      'rate_limit_per_user',
    };
    return Channel(
      id: SnowflakeId.fromJson(json['id']),
      type: requiredValue<int>(json, 'type', 'Channel'),
      guildId: guildId == null ? null : SnowflakeId(guildId),
      name: nullableString(json, 'name', 'Channel'),
      topic: nullableString(json, 'topic', 'Channel'),
      position: nullableInt(json, 'position', 'Channel'),
      parentId: parentId == null ? null : SnowflakeId(parentId),
      lastMessageId: lastMessageId == null ? null : SnowflakeId(lastMessageId),
      nsfw: nullableBool(json, 'nsfw', 'Channel'),
      rateLimitPerUser: nullableInt(json, 'rate_limit_per_user', 'Channel'),
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{
      'id': id.toJson(),
      'type': type,
    };
    if (guildId != null) json['guild_id'] = guildId!.toJson();
    if (name != null) json['name'] = name;
    if (topic != null) json['topic'] = topic;
    if (position != null) json['position'] = position;
    if (parentId != null) json['parent_id'] = parentId!.toJson();
    if (lastMessageId != null) {
      json['last_message_id'] = lastMessageId!.toJson();
    }
    if (nsfw != null) json['nsfw'] = nsfw;
    if (rateLimitPerUser != null) {
      json['rate_limit_per_user'] = rateLimitPerUser;
    }
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() => 'Channel(id: $id, type: $type)';
}
