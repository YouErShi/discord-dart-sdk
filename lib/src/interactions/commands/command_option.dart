class CommandChoice {
  const CommandChoice({required this.name, required this.value});
  final String name;
  final Object value;
  Map<String, Object?> toJson() => <String, Object?>{
        'name': name,
        'value': value,
      };
}

class CommandOption {
  const CommandOption({
    required this.type,
    required this.name,
    this.description,
    this.required,
    this.choices = const [],
  });
  final int type;
  final String name;
  final String? description;
  final bool? required;
  final List<CommandChoice> choices;

  Map<String, Object?> toJson() => <String, Object?>{
        'type': type,
        'name': name,
        if (description != null) 'description': description,
        if (required != null) 'required': required,
        if (choices.isNotEmpty)
          'choices': choices.map((choice) => choice.toJson()).toList(),
      };
}
