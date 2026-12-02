class CommandOptionValue {
  const CommandOptionValue({
    required this.name,
    required this.value,
    this.type,
  });
  final String name;
  final Object value;
  final int? type;
}

class CommandInteractionData {
  const CommandInteractionData({
    required this.name,
    this.options = const [],
  });
  final String name;
  final List<CommandOptionValue> options;

  factory CommandInteractionData.fromJson(Object? value) {
    if (value is! Map) {
      throw ArgumentError.value(
          value, 'data', 'Command data must be an object');
    }
    final name = value['name'];
    if (name is! String) {
      throw ArgumentError.value(name, 'name', 'Command name is required');
    }
    final rawOptions = value['options'];
    final options = <CommandOptionValue>[];
    if (rawOptions is List) {
      for (final raw in rawOptions) {
        if (raw is Map && raw['name'] is String && raw.containsKey('value')) {
          options.add(CommandOptionValue(
            name: raw['name'] as String,
            value: raw['value'] as Object,
            type: raw['type'] is int ? raw['type'] as int : null,
          ));
        }
      }
    }
    return CommandInteractionData(
      name: name,
      options: List<CommandOptionValue>.unmodifiable(options),
    );
  }
}
