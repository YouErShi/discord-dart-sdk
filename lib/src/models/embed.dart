import '../exceptions/serialization_exception.dart';
import 'model_json.dart';

class EmbedFooter {
  const EmbedFooter({
    required this.text,
    this.iconUrl,
    this.proxyIconUrl,
  });
  final String text;
  final Uri? iconUrl;
  final Uri? proxyIconUrl;

  factory EmbedFooter.fromJson(Object? value) {
    final json = jsonMap(value, 'EmbedFooter');
    return EmbedFooter(
      text: requiredString(json, 'text', 'EmbedFooter'),
      iconUrl: nullableUri(json, 'icon_url', 'EmbedFooter'),
      proxyIconUrl: nullableUri(json, 'proxy_icon_url', 'EmbedFooter'),
    );
  }

  JsonMap toJson() => Map<String, Object?>.unmodifiable({
        'text': text,
        if (iconUrl != null) 'icon_url': iconUrl.toString(),
        if (proxyIconUrl != null) 'proxy_icon_url': proxyIconUrl.toString(),
      });
}

class EmbedMedia {
  const EmbedMedia({this.url, this.proxyUrl, this.height, this.width});
  final Uri? url;
  final Uri? proxyUrl;
  final int? height;
  final int? width;

  factory EmbedMedia.fromJson(Object? value) {
    final json = jsonMap(value, 'EmbedMedia');
    return EmbedMedia(
      url: nullableUri(json, 'url', 'EmbedMedia'),
      proxyUrl: nullableUri(json, 'proxy_url', 'EmbedMedia'),
      height: nullableInt(json, 'height', 'EmbedMedia'),
      width: nullableInt(json, 'width', 'EmbedMedia'),
    );
  }

  JsonMap toJson() => Map<String, Object?>.unmodifiable({
        if (url != null) 'url': url.toString(),
        if (proxyUrl != null) 'proxy_url': proxyUrl.toString(),
        if (height != null) 'height': height,
        if (width != null) 'width': width,
      });
}

class EmbedAuthor {
  const EmbedAuthor({
    required this.name,
    this.url,
    this.iconUrl,
    this.proxyIconUrl,
  });
  final String name;
  final Uri? url;
  final Uri? iconUrl;
  final Uri? proxyIconUrl;

  factory EmbedAuthor.fromJson(Object? value) {
    final json = jsonMap(value, 'EmbedAuthor');
    return EmbedAuthor(
      name: requiredString(json, 'name', 'EmbedAuthor'),
      url: nullableUri(json, 'url', 'EmbedAuthor'),
      iconUrl: nullableUri(json, 'icon_url', 'EmbedAuthor'),
      proxyIconUrl: nullableUri(json, 'proxy_icon_url', 'EmbedAuthor'),
    );
  }

  JsonMap toJson() => Map<String, Object?>.unmodifiable({
        'name': name,
        if (url != null) 'url': url.toString(),
        if (iconUrl != null) 'icon_url': iconUrl.toString(),
        if (proxyIconUrl != null) 'proxy_icon_url': proxyIconUrl.toString(),
      });
}

class EmbedField {
  const EmbedField({required this.name, required this.value, this.inline});
  final String name;
  final String value;
  final bool? inline;

  factory EmbedField.fromJson(Object? value) {
    final json = jsonMap(value, 'EmbedField');
    return EmbedField(
      name: requiredString(json, 'name', 'EmbedField'),
      value: requiredString(json, 'value', 'EmbedField'),
      inline: nullableBool(json, 'inline', 'EmbedField'),
    );
  }

  JsonMap toJson() => Map<String, Object?>.unmodifiable({
        'name': name,
        'value': value,
        if (inline != null) 'inline': inline,
      });
}

class Embed {
  Embed({
    this.title,
    this.type,
    this.description,
    this.url,
    this.timestamp,
    this.color,
    this.footer,
    this.image,
    this.thumbnail,
    this.author,
    List<EmbedField> fields = const [],
    Map<String, Object?> extraFields = const {},
  })  : fields = List<EmbedField>.unmodifiable(List.of(fields)),
        extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final String? title;
  final String? type;
  final String? description;
  final Uri? url;
  final DateTime? timestamp;
  final int? color;
  final EmbedFooter? footer;
  final EmbedMedia? image;
  final EmbedMedia? thumbnail;
  final EmbedAuthor? author;
  final List<EmbedField> fields;
  final Map<String, Object?> extraFields;

  factory Embed.fromJson(Object? value) {
    final json = jsonMap(value, 'Embed');
    const known = {
      'title',
      'type',
      'description',
      'url',
      'timestamp',
      'color',
      'footer',
      'image',
      'thumbnail',
      'author',
      'fields',
    };
    final rawFields = json['fields'];
    final fields = rawFields == null
        ? <EmbedField>[]
        : (rawFields is List
            ? rawFields
                .map((item) => EmbedField.fromJson(item))
                .toList(growable: false)
            : throw const DiscordSerializationException(
                'Embed.fields has an invalid type'));
    return Embed(
      title: nullableString(json, 'title', 'Embed'),
      type: nullableString(json, 'type', 'Embed'),
      description: nullableString(json, 'description', 'Embed'),
      url: nullableUri(json, 'url', 'Embed'),
      timestamp: nullableUtcDateTime(json, 'timestamp', 'Embed'),
      color: nullableInt(json, 'color', 'Embed'),
      footer:
          json['footer'] == null ? null : EmbedFooter.fromJson(json['footer']),
      image: json['image'] == null ? null : EmbedMedia.fromJson(json['image']),
      thumbnail: json['thumbnail'] == null
          ? null
          : EmbedMedia.fromJson(json['thumbnail']),
      author:
          json['author'] == null ? null : EmbedAuthor.fromJson(json['author']),
      fields: List<EmbedField>.unmodifiable(fields),
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{};
    if (title != null) json['title'] = title;
    if (type != null) json['type'] = type;
    if (description != null) json['description'] = description;
    if (url != null) json['url'] = url.toString();
    if (timestamp != null) {
      json['timestamp'] = timestamp!.toUtc().toIso8601String();
    }
    if (color != null) json['color'] = color;
    if (footer != null) json['footer'] = footer!.toJson();
    if (image != null) json['image'] = image!.toJson();
    if (thumbnail != null) json['thumbnail'] = thumbnail!.toJson();
    if (author != null) json['author'] = author!.toJson();
    json['fields'] = fields.map((field) => field.toJson()).toList();
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() => 'Embed(title: $title)';
}
