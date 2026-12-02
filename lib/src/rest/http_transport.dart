import 'package:http/http.dart' as http;

import 'http_request.dart';
import 'http_response.dart';

abstract interface class HttpTransport {
  Future<HttpResponse> send(HttpRequest request);
  void close();
}

class PackageHttpTransport implements HttpTransport {
  PackageHttpTransport([http.Client? client])
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;
  bool _closed = false;

  @override
  Future<HttpResponse> send(HttpRequest request) async {
    if (_closed) throw StateError('HTTP transport is closed');
    final response =
        await _client.send(http.Request(request.method, request.uri)
          ..headers.addAll(request.headers)
          ..body = request.body is String ? request.body! as String : '');
    final body = await response.stream.bytesToString();
    return HttpResponse(
      statusCode: response.statusCode,
      headers: response.headers,
      body: body,
    );
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    if (_ownsClient) _client.close();
  }
}
