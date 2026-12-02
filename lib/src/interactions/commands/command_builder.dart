import 'command_option.dart';

class CommandBuilder {
  CommandBuilder(this.name, {this.description, this.type = 1});

  final String name;
  final String? description;
  final int type;
  final List<CommandOption> _options = [];

  CommandBuilder addOption(CommandOption option) {
    _options.add(option);
    return this;
  }

  Map<String, Object?> build() {
    if (name.isEmpty || name.length > 32) {
      throw ArgumentError.value(name, 'name', 'Invalid command name length');
    }
    if (!RegExp(r'^[-_\p{L}\p{N} ]+$', unicode: true).hasMatch(name)) {
      throw ArgumentError.value(name, 'name', 'Invalid command name');
    }
    if (type == 1 &&
        (description == null ||
            description!.isEmpty ||
            description!.length > 100)) {
      throw ArgumentError.value(
        description,
        'description',
        'Chat-input commands require a valid description',
      );
    }
    if (_options.length > 25) {
      throw ArgumentError.value(
        _options,
        'options',
        'A command may contain at most 25 options',
      );
    }
    return <String, Object?>{
      'name': name,
      'type': type,
      if (description != null) 'description': description,
      if (_options.isNotEmpty)
        'options': _options.map((option) => option.toJson()).toList(),
    };
  }
}
