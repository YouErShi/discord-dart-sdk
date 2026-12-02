import '../exceptions/serialization_exception.dart';

typedef JsonMap = Map<String, Object?>;

JsonMap jsonMap(Object? value, String path) {
  if (value is Map) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw DiscordSerializationException('$path contains a non-string key');
      }
      result[entry.key as String] = entry.value;
    }
    return result;
  }
  throw DiscordSerializationException('$path must be a JSON object');
}

T requiredValue<T>(JsonMap json, String key, String path) {
  if (!json.containsKey(key)) {
    throw DiscordSerializationException('$path.$key is required');
  }
  final value = json[key];
  if (value is T) {
    return value;
  }
  throw DiscordSerializationException('$path.$key has an invalid type');
}

String requiredString(JsonMap json, String key, String path) =>
    requiredValue<String>(json, key, path);

T? nullableValue<T>(JsonMap json, String key, String path) {
  if (!json.containsKey(key) || json[key] == null) {
    return null;
  }
  final value = json[key];
  if (value is T) {
    return value;
  }
  throw DiscordSerializationException('$path.$key has an invalid type');
}

String? nullableString(JsonMap json, String key, String path) =>
    nullableValue<String>(json, key, path);

int? nullableInt(JsonMap json, String key, String path) =>
    nullableValue<int>(json, key, path);

bool? nullableBool(JsonMap json, String key, String path) =>
    nullableValue<bool>(json, key, path);

double? nullableDouble(JsonMap json, String key, String path) =>
    nullableValue<double>(json, key, path);

DateTime? nullableUtcDateTime(JsonMap json, String key, String path) {
  final value = nullableString(json, key, path);
  if (value == null) {
    return null;
  }
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    throw DiscordSerializationException('$path.$key is not a valid timestamp');
  }
  return parsed.toUtc();
}

Uri? nullableUri(JsonMap json, String key, String path) {
  final value = nullableString(json, key, path);
  if (value == null) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri == null) {
    throw DiscordSerializationException('$path.$key is not a valid URI');
  }
  return uri;
}

Map<String, Object?> unknownJsonFields(
  JsonMap json,
  Set<String> knownKeys,
) {
  final result = <String, Object?>{};
  for (final entry in json.entries) {
    if (!knownKeys.contains(entry.key)) {
      result[entry.key] = entry.value;
    }
  }
  return Map<String, Object?>.unmodifiable(result);
}

Object? cloneJson(Object? value) {
  if (value is Map) {
    return Map<String, Object?>.unmodifiable({
      for (final entry in value.entries)
        if (entry.key is String) entry.key as String: cloneJson(entry.value),
    });
  }
  if (value is List) {
    return List<Object?>.unmodifiable(value.map(cloneJson));
  }
  return value;
}
