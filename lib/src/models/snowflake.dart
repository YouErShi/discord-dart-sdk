import '../exceptions/serialization_exception.dart';

class SnowflakeId implements Comparable<SnowflakeId> {
  SnowflakeId(this.value) {
    if (!RegExp(r'^-?[0-9]+$').hasMatch(value)) {
      throw ArgumentError.value(value, 'value', 'Snowflake must be decimal');
    }
    if (value.startsWith('-') || value.startsWith('0') && value.length > 1) {
      throw ArgumentError.value(value, 'value', 'Snowflake must be canonical');
    }
  }

  factory SnowflakeId.fromJson(Object? value, {bool compatibility = false}) {
    if (value is String) {
      try {
        return SnowflakeId(value);
      } on ArgumentError {
        throw const DiscordSerializationException('Invalid SnowflakeId');
      }
    }
    if (compatibility && value is int) {
      if (value < 0 || value > 9007199254740991) {
        throw const DiscordSerializationException(
          'Compatibility Snowflake exceeds the safe integer range',
        );
      }
      return SnowflakeId(value.toString());
    }
    throw const DiscordSerializationException('SnowflakeId must be a string');
  }

  final String value;

  String toJson() => value;

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) =>
      other is SnowflakeId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  int compareTo(SnowflakeId other) {
    if (value.length != other.value.length) {
      return value.length.compareTo(other.value.length);
    }
    return value.compareTo(other.value);
  }
}
