import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/json_transport.dart';
import 'package:sky_state/domain/air_quality_repository.dart';

void main() {
  test('actual HTTP status, malformed body and oversized body map to safe failures', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      if (request.uri.path == '/status') {
        request.response.statusCode = 503;
        request.response.write('not shown to user');
      } else if (request.uri.path == '/large') {
        request.response.write('x' * (1024 * 1024 + 10));
      } else {
        request.response.write('{malformed json');
      }
      await request.response.close();
    });
    final transport = JsonTransport();
    try {
      for (final (path, kind) in [
        ('/status', FailureKind.service),
        ('/bad', FailureKind.invalidData),
        ('/large', FailureKind.invalidData),
      ]) {
        await expectLater(
          transport.get(
            Uri.parse('http://127.0.0.1:${server.port}$path'),
            path,
          ),
          throwsA(isA<AirQualityFailure>().having((e) => e.kind, 'kind', kind)),
        );
      }
    } finally {
      transport.close();
      await server.close(force: true);
    }
  });
}
