import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/weather_repository.dart';
import 'package:sky_state/domain/air_quality_repository.dart';
import 'package:sky_state/domain/region.dart';
import 'package:sky_state/domain/weather.dart';
import 'package:sky_state/presentation/air_quality_controller.dart';
import 'package:sky_state/presentation/weather_card.dart';

import 'stage2_test.dart' show ImmediateAir;

Map<String, dynamic> weatherFixture() => {
  'timezone': 'Asia/Seoul',
  'utc_offset_seconds': 32400,
  'current_units': {
    'time': 'unixtime',
    'temperature_2m': '°C',
    'apparent_temperature': '°C',
    'relative_humidity_2m': '%',
    'weather_code': 'wmo code',
    'is_day': '',
  },
  'current': {
    'time': DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000,
    'temperature_2m': -2.3,
    'apparent_temperature': -5.6,
    'relative_humidity_2m': 0,
    'weather_code': 0,
    'is_day': 0,
  },
  'daily_units': {
    'time': 'unixtime',
    'weather_code': 'wmo code',
    'temperature_2m_max': '°C',
    'temperature_2m_min': '°C',
  },
  'daily': {
    'time': List.generate(
      7,
      (i) =>
          DateTime.utc(
            2026,
            11,
            11 + i,
          ).subtract(const Duration(hours: 9)).millisecondsSinceEpoch ~/
          1000,
    ),
    'weather_code': <Object?>[0, 2, 63, 73, 95, 999, null],
    'temperature_2m_max': <Object?>[0, 1, 2, 3, 4, 5, null],
    'temperature_2m_min': <Object?>[-5, -4, -3, -2, -1, 0, null],
  },
};

class QueuedWeather implements WeatherRepository {
  final requests = <Completer<WeatherReport>>[];
  @override
  Future<WeatherReport> fetch(Region r) {
    final c = Completer<WeatherReport>();
    requests.add(c);
    return c.future;
  }

  @override
  void close() {}
}

void main() {
  test('Korean midnight produces the correct seven calendar dates, including negative/zero/null', () {
    final json = weatherFixture();
    final current = OpenMeteoWeatherRepository.parseCurrent(json);
    expect(current.apparentTemperature, -5.6);
    expect(current.humidity, 0);
    expect(current.isDay, false);
    final days = OpenMeteoWeatherRepository.parseDaily(json);
    expect(days.length, 7);
    expect(days.first.date, DateTime.utc(2026, 11, 11));
    expect(days.last.date, DateTime.utc(2026, 11, 17));
    expect(days.first.maximum, 0);
    expect(days.first.minimum, -5);
    expect(days.last.maximum, isNull);
    expect(days.last.minimum, isNull);
    expect(days.last.weatherCode, isNull);
  });

  test('daily arrays cannot silently shift dates, accept bad units or invert high/low', () {
    final mutations = <void Function(Map<String, dynamic>)>[
      (j) => (j['daily']['temperature_2m_min'] as List).removeLast(),
      (j) => j['daily_units']['temperature_2m_max'] = '°F',
      (j) => j['utc_offset_seconds'] = 0,
      (j) => j['daily']['time'][1] = j['daily']['time'][0],
      (j) => j['daily']['time'][0] += 3600,
      (j) => j['daily']['temperature_2m_min'][0] = 1,
      (j) => j['daily']['temperature_2m_max'][0] = double.nan,
      (j) => j['daily']['weather_code'][0] = 'rain',
    ];
    for (final mutate in mutations) {
      final json = weatherFixture();
      mutate(json);
      expect(
        () => OpenMeteoWeatherRepository.parseDaily(json),
        throwsFormatException,
      );
    }
    final badHumidity = weatherFixture()
      ..['current']['relative_humidity_2m'] = 101;
    expect(
      () => OpenMeteoWeatherRepository.parseCurrent(badHumidity),
      throwsFormatException,
    );
  });

  test('forecast format failure retains actual current weather; empty daily is not dummy data', () async {
    var json = weatherFixture();
    json['daily']['temperature_2m_max'] = [];
    final repo = OpenMeteoWeatherRepository(
      Uri.https('example.invalid', '/weather'),
      request: (_) async => json,
    );
    final report = await repo.fetch(Region.defaults.first);
    expect(report.current.temperature, -2.3);
    expect(report.forecastFailure, FailureKind.invalidData);
    expect(report.forecast, isEmpty);
    json = weatherFixture()..remove('daily');
    final empty = await repo.fetch(Region.defaults.first);
    expect(empty.forecastFailure, isNull);
    expect(empty.forecast, isEmpty);
    expect(empty.current.temperature, -2.3);
    repo.close();
  });

  test('WMO rain, snow, storms and unknown codes remain distinct', () {
    expect(conditionFor(63), WeatherCondition.rain);
    expect(conditionFor(73), WeatherCondition.snow);
    expect(conditionFor(97), WeatherCondition.thunderstorm);
    expect(conditionFor(null), WeatherCondition.unknown);
    expect(conditionFor(999), WeatherCondition.unknown);
  });

  test(
    'late weather cannot overwrite a refreshed forecast for the same region',
    () async {
      final weather = QueuedWeather();
      final controller = AirQualityController(
        ImmediateAir(),
        weatherRepository: weather,
      );
      WeatherReport report(double value) => WeatherReport(
        current: CurrentWeather(value, DateTime.now().toUtc()),
        fetchedAt: DateTime.now().toUtc(),
        forecast: [
          DailyForecast(date: DateTime.utc(2026, 11, 11), maximum: value),
        ],
      );
      final first = controller.select(Region.defaults.first);
      final second = controller.select(Region.defaults.first);
      weather.requests[1].complete(report(12));
      await second;
      weather.requests[0].complete(report(99));
      await first;
      expect(
        controller
            .stateOf(Region.defaults.first)
            .weather!
            .forecast
            .first
            .maximum,
        12,
      );
      controller.dispose();
    },
  );

  testWidgets(
    'small screen/large text still reaches day seven by horizontal swipe',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final json = weatherFixture();
      final report = WeatherReport(
        current: OpenMeteoWeatherRepository.parseCurrent(json),
        fetchedAt: DateTime.now().toUtc(),
        forecast: OpenMeteoWeatherRepository.parseDaily(json),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: WeatherCard(
                state: RegionState(weather: report),
                retry: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('체감온도'), findsOneWidget);
      expect(find.text('0 %'), findsOneWidget);
      final strip = find.byKey(const Key('weather-forecast-scroll'));
      await tester.ensureVisible(strip);
      await tester.pumpAndSettle();
      await tester.drag(strip, const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(find.text('11/17').hitTestable(), findsOneWidget);
      expect(find.textContaining('최고\n자료 없음'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'missing forecast gives a real retry without hiding current weather',
    (tester) async {
      var retries = 0;
      final report = WeatherReport(
        current: CurrentWeather(0, DateTime.now().toUtc()),
        fetchedAt: DateTime.now().toUtc(),
        forecastFailure: FailureKind.invalidData,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WeatherCard(
                state: RegionState(weather: report),
                retry: () => retries++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0.0 °C'), findsOneWidget);
      expect(
        find.text('날씨 예보를 읽지 못했습니다. 현재 날씨는 아래 기준 시각의 자료입니다.'),
        findsOneWidget,
      );
      expect(find.byType(ForecastStrip), findsNothing);
      await tester.ensureVisible(find.text('다시 시도'));
      await tester.tap(find.text('다시 시도'));
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
