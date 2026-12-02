import 'dart:convert';

class LogRedactor {
  const LogRedactor();

  static const _sensitiveKeys = {
    'authorization',
    'token',
    'interaction_token',
    'webhook_token',
  };

  String redactText(String text) {
    var result = text;
    result = result.replaceAll(
        RegExp(r'Bot\s+[^\s,;]+', caseSensitive: false), 'Bot [REDACTED]');
    return result;
  }

  Object? redact(Object? value) {
    if (value is Map) {
      final result = <String, Object?>{};
      for (final entry in value.entries) {
        if (entry.key is String &&
            _sensitiveKeys.contains((entry.key as String).toLowerCase())) {
          result[entry.key as String] = '[REDACTED]';
        } else {
          result[entry.key as String] = redact(entry.value);
        }
      }
      return result;
    }
    if (value is List) return value.map(redact).toList(growable: false);
    if (value is String) return redactText(value);
    return value;
  }

  String redactJson(String json) {
    try {
      final decoded = jsonDecode(json);
      return jsonEncode(redact(decoded));
    } catch (_) {
      return '[REDACTED]';
    }
  }
}
