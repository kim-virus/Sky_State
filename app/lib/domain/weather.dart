import 'region.dart';
import 'air_quality_repository.dart';

class CurrentWeather {
  const CurrentWeather(
    this.temperature,
    this.referenceTime, {
    this.apparentTemperature,
    this.humidity,
    this.weatherCode,
    this.isDay,
  });
  final double? temperature;
  final DateTime referenceTime;
  final double? apparentTemperature;
  final double? humidity;
  final int? weatherCode;
  final bool? isDay;
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    this.weatherCode,
    this.maximum,
    this.minimum,
  });

  /// Calendar date in Korea, stored as UTC components. Do not call toLocal().
  final DateTime date;
  final int? weatherCode;
  final double? maximum;
  final double? minimum;
  bool get hasMissingValue =>
      weatherCode == null || maximum == null || minimum == null;
}

class WeatherReport {
  WeatherReport({
    required this.current,
    required this.fetchedAt,
    List<DailyForecast> forecast = const [],
    this.forecastFailure,
  }) : forecast = List.unmodifiable(forecast);
  final CurrentWeather current;
  final DateTime fetchedAt;
  final List<DailyForecast> forecast;
  final FailureKind? forecastFailure;
}

abstract interface class WeatherRepository {
  Future<WeatherReport> fetch(Region region);
  void close();
}

enum WeatherCondition {
  clear,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  freezingRain,
  rain,
  showers,
  snow,
  snowShowers,
  thunderstorm,
  unknown,
}

WeatherCondition conditionFor(int? code) => switch (code) {
  0 => WeatherCondition.clear,
  1 => WeatherCondition.mainlyClear,
  2 => WeatherCondition.partlyCloudy,
  3 => WeatherCondition.overcast,
  45 || 48 => WeatherCondition.fog,
  51 || 53 || 55 => WeatherCondition.drizzle,
  56 || 57 || 66 || 67 => WeatherCondition.freezingRain,
  61 || 63 || 65 => WeatherCondition.rain,
  80 || 81 || 82 => WeatherCondition.showers,
  71 || 73 || 75 || 77 => WeatherCondition.snow,
  85 || 86 => WeatherCondition.snowShowers,
  95 || 96 || 97 || 99 => WeatherCondition.thunderstorm,
  _ => WeatherCondition.unknown,
};
