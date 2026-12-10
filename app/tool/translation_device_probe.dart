// Explicit Android test entry point. Never included in lib/main.dart or enabled
// by a runtime setting. Contains no Firebase login or cloud mutations.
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

const offline = bool.fromEnvironment('QA_OFFLINE');
const screenPerformance = bool.fromEnvironment('QA_SCREEN');
final status = ValueNotifier('Starting actual on-device translation checks…');
void report(String name, Object value) {
  debugPrint('SKY_STATE_QA ${jsonEncode({'test': name, 'value': value})}');
  status.value = '$name\n$value';
}

void require(bool value, String message) {
  if (!value) throw StateError(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ValueListenableBuilder<String>(
              valueListenable: status,
              builder: (_, value, _) => Text(value),
            ),
          ),
        ),
      ),
    ),
  );
  try {
    await runChecks();
    report('complete', true);
  } catch (e) {
    report('failed', e.runtimeType.toString());
  }
}

Future<void> runChecks() async {
  final engine = MlKitTranslationEngine();
  final service = TranslationController(engine, PreferencesTranslationCache());
  await service.refresh();
  if (screenPerformance) {
    await measureScreen(service, engine);
    service.dispose();
    return;
  }
  if (!offline) {
    for (final target in [AppLanguage.korean, AppLanguage.chinese]) {
      report('download_start', target.code);
      final time = Stopwatch()..start();
      await service.download(target);
      require(
        service.states[target] == ModelState.installed,
        'Model download failed',
      );
      report('download_${target.code}_ms', time.elapsedMilliseconds);
    }
  } else {
    require(
      await engine.isInstalled(AppLanguage.korean),
      'Persisted Korean model missing',
    );
    require(
      await engine.isInstalled(AppLanguage.chinese),
      'Persisted Chinese model missing',
    );
    report('models_survived_restart', true);
  }
  final sources = [
    'The air quality model indicates a good concentration range.',
    'The air quality model indicates a moderate concentration range.',
    'The air quality model indicates a poor concentration range.',
    'Some particulate information is unavailable for this region.',
    'Current conditions are estimated by a global atmospheric model.',
    'The weather model indicates clear skies near this region.',
    'The weather model indicates clouds near this region.',
    'The weather model indicates rain near this region.',
    'The weather model indicates snow near this region.',
    'The weather model indicates fog near this region.',
    'The forecast may change when new weather data arrives.',
    'The reference time is displayed below the concentration.',
    'Missing values are marked as unavailable in the card.',
    'Both particulate grades are shown beside their concentrations.',
    'The overall reference grade uses the worse particulate grade.',
    'These values are estimates rather than station observations.',
    'The selected location uses representative geographic coordinates.',
    'Check the source before comparing data from different providers.',
    'Offline translation does not fetch new weather information.',
    'The displayed guidance is based on currently available data.',
  ];
  for (final target in [AppLanguage.korean, AppLanguage.chinese]) {
    final times = <int>[];
    final total = Stopwatch()..start();
    for (final sentence in sources) {
      final text = offline
          ? '$sentence This sentence is translated while the device is offline.'
          : sentence;
      final result = await service.translate(
        text,
        target.code,
        bypassCache: true,
      );
      require(
        result.origin == TranslationOrigin.model &&
            result.text.trim().isNotEmpty &&
            result.text != text,
        'Native translation did not succeed',
      );
      require(
        target == AppLanguage.korean
            ? RegExp('[가-힣]').hasMatch(result.text)
            : RegExp('[\u4e00-\u9fff]').hasMatch(result.text),
        'Expected script missing',
      );
      times.add(result.elapsed.inMicroseconds);
    }
    report('${offline ? "offline" : "online"}_${target.code}_20_messages', {
      'microseconds': times,
      'total_ms': total.elapsedMilliseconds,
      'cache_bypassed': true,
    });
    final first = offline
        ? '${sources.first} This sentence is translated while the device is offline.'
        : sources.first;
    final cached = await service.translate(first, target.code);
    require(
      cached.origin == TranslationOrigin.cache,
      'Successful translation cache not reused',
    );
    report('cache_${target.code}_microseconds', cached.elapsed.inMicroseconds);
  }
  final unsupported = await service.translate('Source retained.', 'xx');
  require(
    unsupported.origin == TranslationOrigin.unsupported &&
        unsupported.text == 'Source retained.',
    'Unsupported fallback failed',
  );
  report('unsupported_retains_source', true);
  if (offline) {
    await service.delete(AppLanguage.chinese);
    require(
      !await engine.isInstalled(AppLanguage.chinese),
      'Deletion not confirmed',
    );
    final missing = await service.translate(sources.first, 'zh');
    require(
      missing.origin == TranslationOrigin.missingModel &&
          missing.text == sources.first,
      'Missing model or cache removal failed',
    );
    report('delete_and_source_fallback', true);
    await service.download(AppLanguage.chinese);
    require(
      service.states[AppLanguage.chinese] == ModelState.failed &&
          !await engine.isInstalled(AppLanguage.chinese),
      'Offline download falsely succeeded',
    );
    report('offline_download_failure_recoverable', true);
  }
  service.dispose();
}

/// Match the implemented screen: fixed ARB labels plus one dynamic guide.
/// This measures text preparation, not frame rendering or API fetch latency.
/// No numeric, personal or cloud data is used in this separate test entry point.
Future<void> measureScreen(
  TranslationController service,
  MlKitTranslationEngine engine,
) async {
  final source =
      '${airGuidance(AirGrade.good)} '
      '${weatherGuidance(WeatherCondition.mainlyClear)}';
  for (final target in [AppLanguage.korean, AppLanguage.chinese]) {
    require(
      await engine.isInstalled(target),
      'Screen test requires installed models',
    );
    final timer = Stopwatch()..start();
    final strings = await AppLocalizations.delegate.load(Locale(target.code));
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
      target.code,
      bypassCache: true,
    );
    final coldTotal = timer.elapsedMicroseconds;
    require(
      fixed.length == 19 &&
          fixed.every((s) => s.isNotEmpty) &&
          cold.origin == TranslationOrigin.model,
      'Screen text preparation failed',
    );
    final warm = await service.translate(
      source,
      target.code,
      bypassCache: true,
    );
    final cached = await service.translate(source, target.code);
    require(
      warm.origin == TranslationOrigin.model &&
          cached.origin == TranslationOrigin.cache,
      'Screen repeat check failed',
    );
    report('screen_${target.code}', {
      'fixed_arb_messages': fixed.length,
      'dynamic_mlkit_messages': 1,
      'cold_text_preparation_us': coldTotal,
      'cold_native_us': cold.elapsed.inMicroseconds,
      'warm_native_us': warm.elapsed.inMicroseconds,
      'cache_us': cached.elapsed.inMicroseconds,
      'cold_within_2s': coldTotal <= 2000000,
      'cache_bypassed_for_cold_and_warm': true,
    });
  }
}
