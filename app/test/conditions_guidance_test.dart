import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/domain/air_quality.dart';
import 'package:sky_state/domain/conditions_guidance.dart';
import 'package:sky_state/domain/weather.dart';

AirQuality air(double? pm10, double? pm25) => AirQuality(
  pm10: pm10,
  pm25: pm25,
  referenceTime: DateTime.utc(2026, 11, 18, 7),
  sourceName: 'SOURCE_NOT_FOR_TRANSLATION',
  sourceUrl: 'https://example.invalid/source',
  providerUrl: 'https://example.invalid/provider',
  licenseUrl: 'https://example.invalid/license',
  dataNotice: 'NOTICE_LOCALIZED_SEPARATELY',
);

void main() {
  test('each weather card category keeps a distinct guidance meaning', () {
    final categories = [null, ...WeatherCondition.values];
    final guidance = categories.map(weatherGuidance).toSet();
    expect(guidance.length, categories.length);
    // Regression: code 2 previously shared the overcast (code 3) sentence.
    final partly = conditionsGuidance(
      air(10, 5),
      CurrentWeather(12, DateTime.utc(2026), weatherCode: 2),
    );
    final overcast = conditionsGuidance(
      air(10, 5),
      CurrentWeather(12, DateTime.utc(2026), weatherCode: 3),
    );
    expect(partly, isNot(overcast));
    expect(partly, endsWith(weatherGuidance(WeatherCondition.partlyCloudy)));
    expect(overcast, endsWith(weatherGuidance(WeatherCondition.overcast)));
  });

  test('guidance uses the worse particulate grade and retains all bands', () {
    expect(AirGrade.values.map(airGuidance).toSet(), hasLength(5));
    expect(
      conditionsGuidance(air(10, 90), null),
      startsWith(airGuidance(AirGrade.veryBad)),
    );
    expect(
      conditionsGuidance(air(100, 10), null),
      startsWith(airGuidance(AirGrade.bad)),
    );
  });

  test('missing air data is never translated as a complete good grade', () {
    for (final item in [air(null, 5), air(10, null), air(null, null)]) {
      final guidance = conditionsGuidance(item, null);
      expect(guidance, startsWith(airGuidance(AirGrade.unknown)));
      expect(guidance, isNot(contains(airGuidance(AirGrade.good))));
    }
  });

  test('unavailable and unknown weather do not claim clear skies', () {
    for (final code in [null, -1, 999]) {
      final result = conditionsGuidance(
        air(10, 5),
        CurrentWeather(12, DateTime.utc(2026), weatherCode: code),
      );
      expect(result, endsWith(weatherGuidance(WeatherCondition.unknown)));
      expect(result, isNot(contains(weatherGuidance(WeatherCondition.clear))));
    }
    expect(
      conditionsGuidance(air(10, 5), null),
      endsWith(weatherGuidance(null)),
    );
  });

  test('numbers, times and source metadata stay outside translation input', () {
    final result = conditionsGuidance(
      air(72.6, 33.4),
      CurrentWeather(
        12.345,
        DateTime.utc(2026, 11, 18, 7, 26),
        humidity: 47.89,
        weatherCode: 61,
      ),
    );
    expect(RegExp(r'\d').hasMatch(result), isFalse);
    expect(result, isNot(contains('SOURCE_NOT_FOR_TRANSLATION')));
    expect(result, isNot(contains('example.invalid')));
    expect(result, isNot(contains('NOTICE_LOCALIZED_SEPARATELY')));
    expect(result, isNot(contains('μg')));
  });
}
