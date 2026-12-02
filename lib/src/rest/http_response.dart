import 'dart:collection';

class HttpResponse {
  HttpResponse({
    required this.statusCode,
    Map<String, String> headers = const {},
    this.body = '',
  }) : headers = UnmodifiableMapView(Map.of(headers));

  final int statusCode;
  final Map<String, String> headers;
  final String body;

  String? header(String name) {
    final lower = name.toLowerCase();
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == lower) return entry.value;
    }
    return null;
  }
}
