import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/open_meteo_repository.dart';
import 'package:sky_state/domain/air_quality.dart';
import 'package:sky_state/domain/air_quality_repository.dart';
import 'package:sky_state/domain/region.dart';

// Synthetic fixtures are test inputs only; production never falls back to them.
Map<String, dynamic> fixture({Object? pm10 = 30, Object? pm25 = 15}) => {
  'current_units': {'time': 'unixtime', 'pm10': 'μg/m³', 'pm2_5': 'μg/m³'},
  'current': {'time': 1700000000, 'pm10': pm10, 'pm2_5': pm25},
};

void main() {
  test('PM10 and PM2.5 boundaries including fractional concentrations', () {
    for (final fine in [false, true]) {
      final limits = fine ? [15.0, 35.0, 75.0] : [30.0, 80.0, 150.0];
      expect(gradeFor(0, fine: fine), AirGrade.good);
      for (var i = 0; i < limits.length; i++) {
        expect(gradeFor(limits[i], fine: fine), AirGrade.values[i]);
        expect(gradeFor(limits[i] + 0.1, fine: fine), AirGrade.values[i + 1]);
      }
      for (final missing in [null, -1.0, double.nan, double.infinity]) {
        expect(gradeFor(missing, fine: fine), AirGrade.unknown);
      }
    }
  });

  test('null/missing are absent; actual zero remains a valid zero', () {
    final absent = OpenMeteoRepository.parseCurrent(
      fixture(pm10: null, pm25: 0),
    );
    expect(absent.pm10, isNull);
    expect(absent.pm25, 0);
    expect(absent.pm25Grade, AirGrade.good);
    expect(absent.overall, AirGrade.unknown);
    final json = fixture();
    (json['current'] as Map).remove('pm2_5');
    expect(OpenMeteoRepository.parseCurrent(json).pm25, isNull);
  });

  test(
    'wrong units, malformed values, absent time and future time are rejected',
    () {
      for (final invalid in [-1, '15', double.nan]) {
        expect(
          () => OpenMeteoRepository.parseCurrent(fixture(pm10: invalid)),
          throwsFormatException,
        );
      }
      final units = fixture();
      (units['current_units'] as Map)['pm10'] = 'AQI';
      expect(
        () => OpenMeteoRepository.parseCurrent(units),
        throwsFormatException,
      );
      for (final time in [null, '1700000000', 9999999999]) {
        final json = fixture();
        (json['current'] as Map)['time'] = time;
        expect(
          () => OpenMeteoRepository.parseCurrent(json),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'epoch is interpreted in UTC, not incorrectly treated as device local time',
    () {
      final data = OpenMeteoRepository.parseCurrent(fixture());
      expect(data.referenceTime.isUtc, isTrue);
      expect(data.referenceTime.toIso8601String(), '2023-11-14T22:13:20.000Z');
    },
  );

  test(
    'each selected region has its own coordinates and only current fields',
    () async {
      final requests = <Uri>[];
      final repo = OpenMeteoRepository(
        Uri.https('example.invalid', '/quality'),
        request: (uri) async {
          requests.add(uri);
          return fixture();
        },
      );
      for (final region in Region.defaults) {
        await repo.fetch(region);
      }
      expect(
        requests.map((u) => u.queryParameters['latitude']).toSet().length,
        3,
      );
      for (final uri in requests) {
        expect(uri.queryParameters['current'], 'pm10,pm2_5');
        expect(uri.queryParameters.containsKey('hourly'), isFalse);
        expect(uri.queryParameters.containsKey('daily'), isFalse);
      }
      repo.close();
    },
  );

  test('network exceptions become safe domain failures', () async {
    final repo = OpenMeteoRepository(
      Uri.https('example.invalid', '/quality'),
      request: (_) async {
        throw const SocketException('test only');
      },
    );
    await expectLater(
      repo.fetch(Region.defaults.first),
      throwsA(
        isA<AirQualityFailure>().having(
          (e) => e.kind,
          'kind',
          FailureKind.network,
        ),
      ),
    );
    repo.close();
  });
}
