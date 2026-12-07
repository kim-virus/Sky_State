import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/air_quality_repository.dart';

typedef JsonRequest = Future<Map<String, dynamic>> Function(Uri uri);

class JsonTransport {
  JsonTransport({this.request, this.timeout = const Duration(seconds: 10)});
  final JsonRequest? request;
  final Duration timeout;
  final Map<String, HttpClient> _clients = {};
  bool _closed = false;

  Future<Map<String, dynamic>> get(Uri uri, String id) async {
    if (_closed) throw const AirQualityFailure(FailureKind.network);
    cancel(id);
    final client = HttpClient()..connectionTimeout = timeout;
    _clients[id] = client;
    try {
      return await (request != null
              ? request!(uri)
              : (() async {
                  final req = await client.getUrl(uri);
                  req.followRedirects = false;
                  req.headers.set(HttpHeaders.acceptHeader, 'application/json');
                  final response = await req.close();
                  if (response.statusCode != 200) {
                    throw const AirQualityFailure(FailureKind.service);
                  }
                  final bytes = <int>[];
                  await for (final chunk in response) {
                    bytes.addAll(chunk);
                    if (bytes.length > 1024 * 1024) {
                      throw const FormatException('Response too large');
                    }
                  }
                  final value = jsonDecode(utf8.decode(bytes));
                  if (value is! Map<String, dynamic>) {
                    throw const FormatException('Expected object');
                  }
                  return value;
                })())
          .timeout(timeout);
    } on AirQualityFailure {
      rethrow;
    } on TimeoutException {
      throw const AirQualityFailure(FailureKind.timeout);
    } on SocketException {
      throw const AirQualityFailure(FailureKind.network);
    } on HandshakeException {
      throw const AirQualityFailure(FailureKind.network);
    } on HttpException {
      throw const AirQualityFailure(FailureKind.network);
    } catch (_) {
      throw const AirQualityFailure(FailureKind.invalidData);
    } finally {
      if (identical(_clients[id], client)) _clients.remove(id);
      client.close(force: true);
    }
  }

  void cancel(String id) => _clients.remove(id)?.close(force: true);
  void close() {
    _closed = true;
    for (final client in _clients.values) {
      client.close(force: true);
    }
    _clients.clear();
  }
}
