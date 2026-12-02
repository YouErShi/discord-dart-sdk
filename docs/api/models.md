# Models and payloads

All model types below are exported by `package:discord_bot_sdk/discord_bot_sdk.dart`.
Nullable fields are shown with `?`. Most model adapters expose
`factory Type.fromJson(Object? value)` and `JsonMap toJson()`; `JsonMap` is the
internal alias `Map<String,Object?>` and is not exported as a named type.

## Snowflake and core entities

- `SnowflakeId(String value)`; `factory SnowflakeId.fromJson(Object? value, {bool compatibility = false})`; `String value`, `String toJson()`, `int compareTo(SnowflakeId other)`. Canonical decimal digits only; numeric JSON is rejected unless compatibility is true and the integer is within JavaScript's safe integer range.
- `User({required SnowflakeId id, String? username, String? discriminator, String? globalName, String? avatarHash, bool? bot, bool? system, int? publicFlags, Map<String,Object?> extraFields = const {}})`. Fields match parameters; `fromJson`, `toJson`.
- `Guild({required SnowflakeId id, String? name, String? iconHash, SnowflakeId? ownerId, int? memberCount, List<String> features = const [], bool? unavailable, Map<String,Object?> extraFields = const {}})`. `fromJson`, `toJson`.
- `Channel({required SnowflakeId id, required int type, SnowflakeId? guildId, String? name, String? topic, int? position, SnowflakeId? parentId, SnowflakeId? lastMessageId, bool? nsfw, int? rateLimitPerUser, Map<String,Object?> extraFields = const {}})`. `fromJson`, `toJson`.
- `Attachment({required SnowflakeId id, required String filename, required Uri url, Uri? proxyUrl, required int size, String? contentType})`. `fromJson`, `toJson`.

## Embeds

- `Embed({String? title, String? type, String? description, Uri? url, DateTime? timestamp, int? color, EmbedFooter? footer, EmbedMedia? image, EmbedMedia? thumbnail, EmbedAuthor? author, List<EmbedField> fields = const [], Map<String,Object?> extraFields = const {}})`.
- `EmbedFooter({required String text, Uri? iconUrl, Uri? proxyIconUrl})`.
- `EmbedMedia({Uri? url, Uri? proxyUrl, int? height, int? width})`.
- `EmbedAuthor({required String name, Uri? url, Uri? iconUrl, Uri? proxyIconUrl})`.
- `EmbedField({required String name, required String value, bool? inline})`.

All five expose `fromJson(Object? value)` factories and `toJson()` methods.

## Message and edit payload

`Message` constructor:

`Message({required SnowflakeId id, required SnowflakeId channelId, SnowflakeId? guildId, User? author, String? content, DateTime? timestamp, DateTime? editedTimestamp, int? type, bool? tts, bool? mentionEveryone, List<User> mentions = const [], List<SnowflakeId> mentionRoles = const [], List<Attachment> attachments = const [], List<Embed> embeds = const [], bool? pinned, int? flags, Map<String,Object?> extraFields = const {}, Set<String> presentKeys = const {}})`.

Public fields correspond to these parameters. `fromJson` preserves present keys
for partial payload round-tripping; `toJson()` serializes the known and
unknown fields.

- `MessageEditValue` is sealed.
- `MessageEditUnset()`, `MessageEditSet<T>(T value)`, and `MessageEditSetNull()`
  are patch value variants.
- `MessageEditPayload({MessageEditValue content = const MessageEditUnset()})`;
  `JsonMap toJson()`. The current serializer supports `String` values for
  content and throws `ArgumentError` for other set-value types.

## Members and Interactions

- `GuildMember({User? user, String? nick, List<SnowflakeId> roles = const [], DateTime? joinedAt, DateTime? premiumSince, bool? pending, String? permissions, Map<String,Object?> extraFields = const {}})`.
- `Interaction({required SnowflakeId id, required SnowflakeId applicationId, required int type, Map<String,Object?>? data, SnowflakeId? guildId, SnowflakeId? channelId, GuildMember? member, User? user, required String token, required int version, Message? message, String? appPermissions, String? locale, String? guildLocale, Map<String,Object?> extraFields = const {}})`. `toString()` omits `token`.

Both have `fromJson(Object? value)` and `toJson()`.

## Application commands

- `ApplicationCommand({SnowflakeId? id, SnowflakeId? applicationId, SnowflakeId? guildId, int? type, required String name, String? description, List<ApplicationCommandOption> options = const [], String? defaultMemberPermissions, List<int> integrationTypes = const [], List<int> contexts = const [], bool? nsfw, Map<String,String> nameLocalizations = const {}, Map<String,String> descriptionLocalizations = const {}, Map<String,Object?> extraFields = const {}})`.
- `ApplicationCommandOption({required int type, required String name, String? description, bool? required, bool? autocomplete, List<ApplicationCommandChoice> choices = const [], List<ApplicationCommandOption> options = const [], List<int> channelTypes = const [], Map<String,Object?> extraFields = const {}})`.
- `ApplicationCommandChoice({required String name, required Object value, Map<String,String> nameLocalizations = const {}})`. JSON values are limited by the adapter to `String`, `int`, or `double`.

Each has `fromJson(Object? value)` and `toJson()`.

## Gateway envelope

`GatewayPayload({required int op, Object? data, int? sequence, String? eventName, Map<String,Object?> extraFields = const {}, bool hasData = false})`.
Fields: `op`, `data`, `sequence`, `eventName`, `extraFields`, `hasData`.
`fromJson(Object? value)` and `toJson()` preserve explicit-null `d` when
`hasData` is true.

## Message request payloads

- `MessageCreatePayload({String? content, List<Embed> embeds = const [], AllowedMentions? allowedMentions})`; `toJson()`.
- `AllowedMentions({List<String> parse = const [], List<SnowflakeId> roles = const [], List<SnowflakeId> users = const [], bool? repliedUser})`; `toJson()`.

An empty content plus no embeds is rejected with
`DiscordSerializationException`.
