import 'dart:collection';

class HttpRequest {
  HttpRequest({
    required this.method,
    required this.uri,
    Map<String, String> headers = const {},
    this.body,
  }) : headers = UnmodifiableMapView(Map.of(headers));

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final Object? body;
}
