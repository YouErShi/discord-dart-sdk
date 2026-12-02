import 'model_json.dart';
import 'snowflake.dart';

class User {
  User({
    required this.id,
    this.username,
    this.discriminator,
    this.globalName,
    this.avatarHash,
    this.bot,
    this.system,
    this.publicFlags,
    Map<String, Object?> extraFields = const {},
  }) : extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final SnowflakeId id;
  final String? username;
  final String? discriminator;
  final String? globalName;
  final String? avatarHash;
  final bool? bot;
  final bool? system;
  final int? publicFlags;
  final Map<String, Object?> extraFields;

  factory User.fromJson(Object? value) {
    final json = jsonMap(value, 'User');
    const known = {
      'id',
      'username',
      'discriminator',
      'global_name',
      'avatar',
      'bot',
      'system',
      'public_flags',
    };
    return User(
      id: SnowflakeId.fromJson(json['id']),
      username: nullableString(json, 'username', 'User'),
      discriminator: nullableString(json, 'discriminator', 'User'),
      globalName: nullableString(json, 'global_name', 'User'),
      avatarHash: nullableString(json, 'avatar', 'User'),
      bot: nullableBool(json, 'bot', 'User'),
      system: nullableBool(json, 'system', 'User'),
      publicFlags: nullableInt(json, 'public_flags', 'User'),
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{'id': id.toJson()};
    if (username != null) json['username'] = username;
    if (discriminator != null) json['discriminator'] = discriminator;
    if (globalName != null) json['global_name'] = globalName;
    if (avatarHash != null) json['avatar'] = avatarHash;
    if (bot != null) json['bot'] = bot;
    if (system != null) json['system'] = system;
    if (publicFlags != null) json['public_flags'] = publicFlags;
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() => 'User(id: $id)';
}
