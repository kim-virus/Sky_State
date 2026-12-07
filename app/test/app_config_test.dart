import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/config/app_config.dart';
import 'package:sky_state/domain/air_quality_repository.dart';

void main() {
  final configurationFailure = throwsA(
    isA<AirQualityFailure>().having(
      (failure) => failure.kind,
      'kind',
      FailureKind.configuration,
    ),
  );

  group('API endpoint configuration', () {
    for (final host in [
      'REPLACE-WITH-HOST.invalid',
      'replace-with-host.invalid',
      'RePlAcE-With-Host.invalid',
    ]) {
      test('rejects placeholder host $host before a request', () {
        expect(
          () => AppConfig.parseEndpoint('https://$host/v1/data'),
          configurationFailure,
        );
      });
    }

    test('rejects an unchanged environment example', () {
      expect(
        () => AppConfig.parseEndpoint(
          'REPLACE_WITH_PUBLIC_HTTPS_AIR_QUALITY_ENDPOINT',
        ),
        configurationFailure,
      );
    });

    test('accepts HTTPS and preserves the case-sensitive path', () {
      final endpoint = AppConfig.parseEndpoint(
        'https://API.EXAMPLE.INVALID/v1/Air-Quality',
      );
      expect(endpoint.scheme, 'https');
      expect(endpoint.host, 'api.example.invalid');
      expect(endpoint.path, '/v1/Air-Quality');
      expect(endpoint.port, 443);
    });

    test('keeps existing rejection of incomplete or unsafe endpoints', () {
      for (final raw in [
        '',
        'http://api.example.invalid/v1/data',
        'https://user@api.example.invalid/v1/data',
        'https://api.example.invalid/v1/data?query=1',
        'https://api.example.invalid/v1/data#fragment',
        'https://api.example.invalid',
        'https://api.example.invalid:8443/v1/data',
      ]) {
        expect(
          () => AppConfig.parseEndpoint(raw),
          configurationFailure,
          reason: raw,
        );
      }
    });
  });
}
