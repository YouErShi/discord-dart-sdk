import 'guild_member.dart';
import 'message.dart';
import 'model_json.dart';
import 'snowflake.dart';
import 'user.dart';

class Interaction {
  Interaction({
    required this.id,
    required this.applicationId,
    required this.type,
    this.data,
    this.guildId,
    this.channelId,
    this.member,
    this.user,
    required this.token,
    required this.version,
    this.message,
    this.appPermissions,
    this.locale,
    this.guildLocale,
    Map<String, Object?> extraFields = const {},
  }) : extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final SnowflakeId id;
  final SnowflakeId applicationId;
  final int type;
  final Map<String, Object?>? data;
  final SnowflakeId? guildId;
  final SnowflakeId? channelId;
  final GuildMember? member;
  final User? user;
  final String token;
  final int version;
  final Message? message;
  final String? appPermissions;
  final String? locale;
  final String? guildLocale;
  final Map<String, Object?> extraFields;

  factory Interaction.fromJson(Object? value) {
    final json = jsonMap(value, 'Interaction');
    const known = {
      'id',
      'application_id',
      'type',
      'data',
      'guild_id',
      'channel_id',
      'member',
      'user',
      'token',
      'version',
      'message',
      'app_permissions',
      'locale',
      'guild_locale',
    };
    final guildId = nullableString(json, 'guild_id', 'Interaction');
    final channelId = nullableString(json, 'channel_id', 'Interaction');
    final rawData = json['data'];
    final data = rawData == null
        ? null
        : Map<String, Object?>.unmodifiable(
            jsonMap(rawData, 'Interaction.data'));
    return Interaction(
      id: SnowflakeId.fromJson(json['id']),
      applicationId: SnowflakeId.fromJson(json['application_id']),
      type: requiredValue<int>(json, 'type', 'Interaction'),
      data: data,
      guildId: guildId == null ? null : SnowflakeId(guildId),
      channelId: channelId == null ? null : SnowflakeId(channelId),
      member:
          json['member'] == null ? null : GuildMember.fromJson(json['member']),
      user: json['user'] == null ? null : User.fromJson(json['user']),
      token: requiredString(json, 'token', 'Interaction'),
      version: requiredValue<int>(json, 'version', 'Interaction'),
      message:
          json['message'] == null ? null : Message.fromJson(json['message']),
      appPermissions: nullableString(json, 'app_permissions', 'Interaction'),
      locale: nullableString(json, 'locale', 'Interaction'),
      guildLocale: nullableString(json, 'guild_locale', 'Interaction'),
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{
      'id': id.toJson(),
      'application_id': applicationId.toJson(),
      'type': type,
      'token': token,
      'version': version,
    };
    if (data != null) json['data'] = Map<String, Object?>.from(data!);
    if (guildId != null) json['guild_id'] = guildId!.toJson();
    if (channelId != null) json['channel_id'] = channelId!.toJson();
    if (member != null) json['member'] = member!.toJson();
    if (user != null) json['user'] = user!.toJson();
    if (message != null) json['message'] = message!.toJson();
    if (appPermissions != null) json['app_permissions'] = appPermissions;
    if (locale != null) json['locale'] = locale;
    if (guildLocale != null) json['guild_locale'] = guildLocale;
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() => 'Interaction(id: $id, type: $type)';
}
