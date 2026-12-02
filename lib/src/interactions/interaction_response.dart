import '../models/embed.dart';
import '../models/model_json.dart';

class InteractionResponse {
  const InteractionResponse({
    required this.type,
    this.content,
    this.embeds = const [],
    this.ephemeral = false,
  });
  final int type;
  final String? content;
  final List<Embed> embeds;
  final bool ephemeral;

  JsonMap toMessageJson() {
    final data = <String, Object?>{};
    if (content != null) data['content'] = content;
    if (embeds.isNotEmpty) {
      data['embeds'] = embeds.map((embed) => embed.toJson()).toList();
    }
    if (ephemeral) data['flags'] = 64;
    return Map<String, Object?>.unmodifiable(data);
  }

  JsonMap toJson() {
    final data = toMessageJson();
    final json = <String, Object?>{
      'type': type,
      if (data.isNotEmpty) 'data': data,
    };
    return Map<String, Object?>.unmodifiable(json);
  }
}
