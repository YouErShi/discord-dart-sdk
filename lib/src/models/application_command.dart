import '../exceptions/serialization_exception.dart';
import 'model_json.dart';
import 'snowflake.dart';

class ApplicationCommandChoice {
  ApplicationCommandChoice({
    required this.name,
    required this.value,
    Map<String, String> nameLocalizations = const {},
  }) : nameLocalizations =
            Map<String, String>.unmodifiable(Map.of(nameLocalizations));

  final String name;
  final Object value;
  final Map<String, String> nameLocalizations;

  factory ApplicationCommandChoice.fromJson(Object? value) {
    final json = jsonMap(value, 'ApplicationCommandChoice');
    final choiceValue = json['value'];
    if (choiceValue is! String &&
        choiceValue is! int &&
        choiceValue is! double) {
      throw const DiscordSerializationException(
        'ApplicationCommandChoice.value must be string, integer, or double',
      );
    }
    return ApplicationCommandChoice(
      name: requiredString(json, 'name', 'ApplicationCommandChoice'),
      value: choiceValue as Object,
      nameLocalizations: _stringMap(json['name_localizations']),
    );
  }

  JsonMap toJson() => Map<String, Object?>.unmodifiable({
        'name': name,
        'value': value,
        if (nameLocalizations.isNotEmpty)
          'name_localizations': nameLocalizations,
      });
}

class ApplicationCommandOption {
  ApplicationCommandOption({
    required this.type,
    required this.name,
    this.description,
    this.required,
    this.autocomplete,
    List<ApplicationCommandChoice> choices = const [],
    List<ApplicationCommandOption> options = const [],
    List<int> channelTypes = const [],
    Map<String, Object?> extraFields = const {},
  })  : choices = List<ApplicationCommandChoice>.unmodifiable(List.of(choices)),
        options = List<ApplicationCommandOption>.unmodifiable(List.of(options)),
        channelTypes = List<int>.unmodifiable(List.of(channelTypes)),
        extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final int type;
  final String name;
  final String? description;
  final bool? required;
  final bool? autocomplete;
  final List<ApplicationCommandChoice> choices;
  final List<ApplicationCommandOption> options;
  final List<int> channelTypes;
  final Map<String, Object?> extraFields;

  factory ApplicationCommandOption.fromJson(Object? value) {
    final json = jsonMap(value, 'ApplicationCommandOption');
    const known = {
      'type',
      'name',
      'description',
      'required',
      'autocomplete',
      'choices',
      'options',
      'channel_types',
    };
    final rawChoices = json['choices'];
    final choices = rawChoices is List
        ? rawChoices
            .map((item) => ApplicationCommandChoice.fromJson(item))
            .toList()
        : <ApplicationCommandChoice>[];
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions
            .map((item) => ApplicationCommandOption.fromJson(item))
            .toList()
        : <ApplicationCommandOption>[];
    final rawChannelTypes = json['channel_types'];
    final channelTypes = rawChannelTypes is List
        ? rawChannelTypes
            .map((item) => item is int
                ? item
                : throw const DiscordSerializationException(
                    'ApplicationCommandOption.channel_types must contain integers'))
            .toList()
        : <int>[];
    return ApplicationCommandOption(
      type: requiredValue<int>(json, 'type', 'ApplicationCommandOption'),
      name: requiredString(json, 'name', 'ApplicationCommandOption'),
      description:
          nullableString(json, 'description', 'ApplicationCommandOption'),
      required: nullableBool(json, 'required', 'ApplicationCommandOption'),
      autocomplete:
          nullableBool(json, 'autocomplete', 'ApplicationCommandOption'),
      choices: choices,
      options: options,
      channelTypes: channelTypes,
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{
      'type': type,
      'name': name,
    };
    if (description != null) json['description'] = description;
    if (required != null) json['required'] = required;
    if (autocomplete != null) json['autocomplete'] = autocomplete;
    if (choices.isNotEmpty) {
      json['choices'] = choices.map((choice) => choice.toJson()).toList();
    }
    if (options.isNotEmpty) {
      json['options'] = options.map((option) => option.toJson()).toList();
    }
    if (channelTypes.isNotEmpty) json['channel_types'] = channelTypes;
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }
}

class ApplicationCommand {
  ApplicationCommand({
    this.id,
    this.applicationId,
    this.guildId,
    this.type,
    required this.name,
    this.description,
    List<ApplicationCommandOption> options = const [],
    this.defaultMemberPermissions,
    List<int> integrationTypes = const [],
    List<int> contexts = const [],
    this.nsfw,
    Map<String, String> nameLocalizations = const {},
    Map<String, String> descriptionLocalizations = const {},
    Map<String, Object?> extraFields = const {},
  })  : options = List<ApplicationCommandOption>.unmodifiable(List.of(options)),
        integrationTypes = List<int>.unmodifiable(List.of(integrationTypes)),
        contexts = List<int>.unmodifiable(List.of(contexts)),
        nameLocalizations =
            Map<String, String>.unmodifiable(Map.of(nameLocalizations)),
        descriptionLocalizations =
            Map<String, String>.unmodifiable(Map.of(descriptionLocalizations)),
        extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final SnowflakeId? id;
  final SnowflakeId? applicationId;
  final SnowflakeId? guildId;
  final int? type;
  final String name;
  final String? description;
  final List<ApplicationCommandOption> options;
  final String? defaultMemberPermissions;
  final List<int> integrationTypes;
  final List<int> contexts;
  final bool? nsfw;
  final Map<String, String> nameLocalizations;
  final Map<String, String> descriptionLocalizations;
  final Map<String, Object?> extraFields;

  factory ApplicationCommand.fromJson(Object? value) {
    final json = jsonMap(value, 'ApplicationCommand');
    const known = {
      'id',
      'application_id',
      'guild_id',
      'type',
      'name',
      'description',
      'options',
      'default_member_permissions',
      'integration_types',
      'contexts',
      'nsfw',
      'name_localizations',
      'description_localizations',
    };
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions
            .map((item) => ApplicationCommandOption.fromJson(item))
            .toList()
        : <ApplicationCommandOption>[];
    final id = nullableString(json, 'id', 'ApplicationCommand');
    final applicationId =
        nullableString(json, 'application_id', 'ApplicationCommand');
    final guildId = nullableString(json, 'guild_id', 'ApplicationCommand');
    return ApplicationCommand(
      id: id == null ? null : SnowflakeId(id),
      applicationId: applicationId == null ? null : SnowflakeId(applicationId),
      guildId: guildId == null ? null : SnowflakeId(guildId),
      type: nullableInt(json, 'type', 'ApplicationCommand'),
      name: requiredString(json, 'name', 'ApplicationCommand'),
      description: nullableString(json, 'description', 'ApplicationCommand'),
      options: options,
      defaultMemberPermissions: nullableString(
          json, 'default_member_permissions', 'ApplicationCommand'),
      integrationTypes: _intList(json['integration_types']),
      contexts: _intList(json['contexts']),
      nsfw: nullableBool(json, 'nsfw', 'ApplicationCommand'),
      nameLocalizations: _stringMap(json['name_localizations']),
      descriptionLocalizations: _stringMap(json['description_localizations']),
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{'name': name};
    if (id != null) json['id'] = id!.toJson();
    if (applicationId != null) {
      json['application_id'] = applicationId!.toJson();
    }
    if (guildId != null) json['guild_id'] = guildId!.toJson();
    if (type != null) json['type'] = type;
    if (description != null) json['description'] = description;
    if (options.isNotEmpty) {
      json['options'] = options.map((option) => option.toJson()).toList();
    }
    if (defaultMemberPermissions != null) {
      json['default_member_permissions'] = defaultMemberPermissions;
    }
    if (integrationTypes.isNotEmpty) {
      json['integration_types'] = integrationTypes;
    }
    if (contexts.isNotEmpty) json['contexts'] = contexts;
    if (nsfw != null) json['nsfw'] = nsfw;
    if (nameLocalizations.isNotEmpty) {
      json['name_localizations'] = nameLocalizations;
    }
    if (descriptionLocalizations.isNotEmpty) {
      json['description_localizations'] = descriptionLocalizations;
    }
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }
}

Map<String, String> _stringMap(Object? value) {
  if (value == null) return const {};
  if (value is! Map) {
    throw const DiscordSerializationException(
      'Localization field must be a JSON object',
    );
  }
  final result = <String, String>{};
  for (final entry in value.entries) {
    if (entry.key is! String || entry.value is! String) {
      throw const DiscordSerializationException(
        'Localization field must contain string values',
      );
    }
    result[entry.key as String] = entry.value as String;
  }
  return Map<String, String>.unmodifiable(result);
}

List<int> _intList(Object? value) {
  if (value == null) return const [];
  if (value is! List || value.any((item) => item is! int)) {
    throw const DiscordSerializationException(
      'Integer list field has an invalid type',
    );
  }
  return List<int>.unmodifiable(value.cast<int>());
}
