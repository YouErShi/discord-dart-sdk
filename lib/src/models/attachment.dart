import '../exceptions/serialization_exception.dart';
import 'model_json.dart';
import 'snowflake.dart';

class Attachment {
  const Attachment({
    required this.id,
    required this.filename,
    required this.url,
    this.proxyUrl,
    required this.size,
    this.contentType,
  });

  final SnowflakeId id;
  final String filename;
  final Uri url;
  final Uri? proxyUrl;
  final int size;
  final String? contentType;

  factory Attachment.fromJson(Object? value) {
    final json = jsonMap(value, 'Attachment');
    final url = nullableUri(json, 'url', 'Attachment');
    if (url == null) {
      throw const DiscordSerializationException(
        'Attachment.url is required',
      );
    }
    return Attachment(
      id: SnowflakeId.fromJson(json['id']),
      filename: requiredString(json, 'filename', 'Attachment'),
      url: url,
      proxyUrl: nullableUri(json, 'proxy_url', 'Attachment'),
      size: requiredValue<int>(json, 'size', 'Attachment'),
      contentType: nullableString(json, 'content_type', 'Attachment'),
    );
  }

  JsonMap toJson() => Map<String, Object?>.unmodifiable({
        'id': id.toJson(),
        'filename': filename,
        'url': url.toString(),
        if (proxyUrl != null) 'proxy_url': proxyUrl.toString(),
        'size': size,
        if (contentType != null) 'content_type': contentType,
      });

  @override
  String toString() => 'Attachment(id: $id, filename: $filename)';
}
