import 'air_quality.dart';
import 'weather.dart';

/// Only app-owned prose enters the translator. Numeric observations, region
/// identifiers, dates, codes and units never enter translation or its cache.
String conditionsGuidance(AirQuality air, CurrentWeather? weather) {
  final condition = weather == null ? null : conditionFor(weather.weatherCode);
  // The invariant model-data notice is localized via ARB in GuidanceCard.
  // Keep only changing conditions in the native inference input.
  return '${airGuidance(air.overall)} ${weatherGuidance(condition)}';
}

String airGuidance(AirGrade grade) => switch (grade) {
  // The exact localized grade stays in the existing ARB grade badge. Describe
  // its concentration band here: "poor" and "rated" were ambiguous in ML Kit.
  AirGrade.good => 'The concentration of particles in the air is low.',
  AirGrade.moderate =>
    'The concentration of particles in the air is at an intermediate level.',
  AirGrade.bad => 'The concentration of particles in the air is high.',
  AirGrade.veryBad => 'The concentration of particles in the air is very high.',
  AirGrade.unknown => 'Some fine dust data is missing. The air quality grade cannot be determined.',
};

String weatherGuidance(WeatherCondition? condition) => condition == null
    ? 'Current weather data is unavailable.'
    : switch (condition) {
        WeatherCondition.clear => 'There are no clouds in the sky.',
        WeatherCondition.mainlyClear => 'There are few clouds in the sky.',
        WeatherCondition.partlyCloudy => 'There are some clouds in the sky.',
        WeatherCondition.overcast => 'Clouds cover the entire sky.',
        WeatherCondition.fog => 'There is fog.',
        WeatherCondition.drizzle => 'Very small raindrops are falling.',
        WeatherCondition.freezingRain =>
          'Rain freezes when it touches the ground.',
        WeatherCondition.rain => 'It is raining.',
        // "Showers" was mistranslated as bathing in both target languages.
        WeatherCondition.showers => 'It is raining intermittently.',
        WeatherCondition.snow => 'It is snowing.',
        WeatherCondition.snowShowers => 'It is snowing intermittently.',
        WeatherCondition.thunderstorm => 'There is thunder and lightning.',
        WeatherCondition.unknown => 'The current weather condition is unknown.',
      };
