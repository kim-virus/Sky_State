// Separate native QA entry point. Only app-owned English test sentences are
// translated/logged. No Firebase initialization, cloud writes or user data.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:sky_state/data/mlkit_translation_engine.dart';
import 'package:sky_state/data/translation_store.dart';
import 'package:sky_state/domain/air_quality.dart';
import 'package:sky_state/domain/conditions_guidance.dart';
import 'package:sky_state/domain/translation.dart';
import 'package:sky_state/domain/weather.dart';
import 'package:sky_state/l10n/app_localizations.dart';
import 'package:sky_state/presentation/translation_controller.dart';

const phase = String.fromEnvironment(
  'QUALITY_PHASE',
  defaultValue: 'candidates',
);
final progress = ValueNotifier('Preparing translation quality checks');
void report(String name, Object value) {
  debugPrint('SKY_STATE_QUALITY ${jsonEncode({'test': name, 'value': value})}');
  progress.value = name;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ValueListenableBuilder<String>(
              valueListenable: progress,
              builder: (_, text, _) => Text(text),
            ),
          ),
        ),
      ),
    ),
  );
  final service = TranslationController(
    MlKitTranslationEngine(),
    PreferencesTranslationCache(),
  );
  try {
    if (phase == 'final') {
      await verifyFinal(service);
      report('complete', true);
      return;
    }
    for (final language in [AppLanguage.korean, AppLanguage.chinese]) {
      report('model_check', language.code);
      await service.download(language);
      if (service.states[language] != ModelState.installed) {
        throw StateError('Required model unavailable');
      }
      report('model_ready', language.code);
    }
    for (final language in [AppLanguage.korean, AppLanguage.chinese]) {
      final corpus = phase == 'refined' ? refinedCandidates : candidates;
      for (final entry in corpus.entries) {
        final result = await service.translate(
          entry.value,
          language.code,
          bypassCache: true,
        );
        if (result.origin != TranslationOrigin.model ||
            result.text.trim().isEmpty) {
          throw StateError('Native candidate translation failed');
        }
        report('candidate', {
          'id': entry.key,
          'language': language.code,
          'source': entry.value,
          'translation': result.text,
          'microseconds': result.elapsed.inMicroseconds,
        });
      }
    }
    report('complete', true);
  } catch (error) {
    report('failed', error.runtimeType.toString());
  } finally {
    service.dispose();
  }
}

void requireNative(TranslationResult result, AppLanguage language) {
  final script = language == AppLanguage.korean
      ? RegExp('[가-힣]')
      : RegExp('[\u4e00-\u9fff]');
  if (result.origin != TranslationOrigin.model ||
      !script.hasMatch(result.text)) {
    throw StateError('Native translation unavailable');
  }
}

Future<void> verifyFinal(TranslationController service) async {
  // Run after models have been installed, with airplane mode enabled and both
  // Wi-Fi and cellular data disabled. Never download a model in this phase.
  await service.refresh();
  final source =
      '${airGuidance(AirGrade.good)} '
      '${weatherGuidance(WeatherCondition.mainlyClear)}';
  for (final language in [AppLanguage.korean, AppLanguage.chinese]) {
    if (service.states[language] != ModelState.installed) {
      throw StateError('Previously installed model missing');
    }
    final timer = Stopwatch()..start();
    final strings = await AppLocalizations.delegate.load(Locale(language.code));
    final fixed = [
      strings.currentAir,
      strings.gradeGood,
      strings.overallNote,
      strings.pm10Description,
      strings.pm25Description,
      strings.guidance,
      strings.currentWeather,
      strings.conditionMainlyClear,
      strings.apparentTemperature,
      strings.humidity,
      strings.forecast,
      strings.forecastHelp,
      strings.today,
      strings.maximum,
      strings.minimum,
      strings.referenceTime,
      strings.source,
      strings.modelDataNotice,
      strings.refresh,
    ];
    final cold = await service.translate(
      source,
      language.code,
      bypassCache: true,
    );
    final total = timer.elapsedMicroseconds;
    requireNative(cold, language);
    if (fixed.length != 19 || fixed.any((text) => text.isEmpty)) {
      throw StateError('Fixed screen messages missing');
    }
    final warm = await service.translate(
      source,
      language.code,
      bypassCache: true,
    );
    requireNative(warm, language);
    final cached = await service.translate(source, language.code);
    if (cached.origin != TranslationOrigin.cache || cached.text != warm.text) {
      throw StateError('Successful translation cache not reused');
    }
    report('screen', {
      'language': language.code,
      'source': source,
      'translation': cold.text,
      'fixed_arb_messages': fixed.length,
      'dynamic_mlkit_messages': 1,
      'cold_text_preparation_us': total,
      'cold_native_us': cold.elapsed.inMicroseconds,
      'warm_native_us': warm.elapsed.inMicroseconds,
      'cache_us': cached.elapsed.inMicroseconds,
      'cold_within_2s': total <= 2000000,
    });
  }
  for (final language in [AppLanguage.korean, AppLanguage.chinese]) {
    for (final grade in AirGrade.values) {
      for (final condition in [null, ...WeatherCondition.values]) {
        final text = '${airGuidance(grade)} ${weatherGuidance(condition)}';
        final result = await service.translate(
          text,
          language.code,
          bypassCache: true,
        );
        requireNative(result, language);
        report('case', {
          'id': '${grade.name}/${condition?.name ?? "absent"}',
          'language': language.code,
          'source': text,
          'translation': result.text,
          'microseconds': result.elapsed.inMicroseconds,
        });
      }
    }
  }
}

const candidates = <String, String>{
  'air_old_good': 'Particulate levels are in the good range.',
  'air_concentration_good':
      'The particulate matter concentration is rated good.',
  'air_concentration_moderate':
      'The particulate matter concentration is rated moderate.',
  'air_concentration_poor':
      'The particulate matter concentration is rated poor.',
  'air_concentration_very_poor':
      'The particulate matter concentration is rated very poor.',
  'air_dust_good': 'The fine dust concentration is rated good.',
  'air_dust_moderate': 'The fine dust concentration is rated moderate.',
  'air_dust_poor': 'The fine dust concentration is rated poor.',
  'air_dust_very_poor': 'The fine dust concentration is rated very poor.',
  'air_band_good':
      'The particulate matter concentration is in the good category.',
  'air_band_moderate':
      'The particulate matter concentration is in the moderate category.',
  'air_band_poor':
      'The particulate matter concentration is in the poor category.',
  'air_band_very_poor':
      'The particulate matter concentration is in the very poor category.',
  'air_missing': 'Some particulate matter data is missing. The overall grade is unavailable.',
  'air_missing_short':
      'The overall grade is unavailable because some dust data is missing.',
  'weather_old_cloudy': 'The weather model indicates cloudy skies.',
  'weather_clear': 'The sky is clear.',
  'weather_mostly_clear': 'The sky is mostly clear.',
  'weather_partly': 'The sky is partly cloudy.',
  'weather_partly_cover': 'Clouds cover part of the sky.',
  'weather_overcast': 'The sky is overcast.',
  'weather_overcast_cover': 'Clouds cover the entire sky.',
  'weather_fog': 'It is foggy.',
  'weather_drizzle': 'It is drizzling.',
  'weather_freezing': 'Rain freezes when it touches the ground.',
  'weather_freezing_term': 'There is freezing rain.',
  'weather_rain': 'It is raining.',
  'weather_showers': 'Rain showers are occurring.',
  'weather_showers_intermittent': 'There are intermittent rain showers.',
  'weather_snow': 'It is snowing.',
  'weather_snow_showers': 'Snow showers are occurring.',
  'weather_snow_intermittent': 'There are intermittent snow showers.',
  'weather_thunder': 'There is a thunderstorm.',
  'weather_missing': 'Current weather data is unavailable.',
  'weather_unknown': 'The current weather condition is unknown.',
  'model_clear': 'The weather model indicates clear skies.',
  'model_mostly_clear': 'The weather model indicates mostly clear skies.',
  'model_partly': 'The weather model indicates partly cloudy skies.',
  'model_overcast': 'The weather model indicates overcast skies.',
  'model_showers': 'The weather model indicates rain showers.',
  'model_snow_showers': 'The weather model indicates snow showers.',
};

const refinedCandidates = <String, String>{
  'air_particles_low': 'The concentration of particles in the air is low.',
  'air_particles_moderate':
      'The concentration of particles in the air is moderate.',
  'air_particles_high': 'The concentration of particles in the air is high.',
  'air_particles_very_high':
      'The concentration of particles in the air is very high.',
  'air_pollution_low': 'Air pollution from fine particles is low.',
  'air_pollution_moderate': 'Air pollution from fine particles is moderate.',
  'air_pollution_high': 'Air pollution from fine particles is high.',
  'air_pollution_very_high': 'Air pollution from fine particles is very high.',
  'air_dust_low': 'The concentration of fine dust is low.',
  'air_dust_moderate': 'The concentration of fine dust is moderate.',
  'air_dust_high': 'The concentration of fine dust is high.',
  'air_dust_very_high': 'The concentration of fine dust is very high.',
  'air_good': 'Air quality based on particulate matter is good.',
  'air_moderate': 'Air quality based on particulate matter is moderate.',
  'air_bad': 'Air quality based on particulate matter is bad.',
  'air_very_bad': 'Air quality based on particulate matter is very bad.',
  'air_missing': 'Some fine dust data is missing. The air quality grade cannot be determined.',
  'air_missing_level': 'The level of air pollution is unknown because some particle data is missing.',
  'weather_clear': 'The weather is clear.',
  'weather_mainly': 'There are few clouds in the sky.',
  'weather_partly': 'There are some clouds in the sky.',
  'weather_clear_no_clouds': 'There are no clouds in the sky.',
  'weather_light_rain': 'Light rain is falling.',
  'weather_small_rain': 'Very small raindrops are falling.',
  'weather_drizzle': 'There is a light drizzle.',
  'weather_rain': 'Rain is falling.',
  'weather_showers': 'It is raining intermittently.',
  'weather_rain_bursts': 'Rain falls in short bursts.',
  'weather_snow': 'Snow is falling.',
  'weather_snow_showers': 'It is snowing intermittently.',
  'weather_snow_bursts': 'Snow falls in short bursts.',
  'weather_fog': 'There is fog.',
  'weather_thunder': 'There is thunder and lightning.',
};
