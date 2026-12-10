import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/translation_store.dart';
import 'package:sky_state/domain/translation.dart';
import 'package:sky_state/presentation/language_controller.dart';
import 'package:sky_state/presentation/translation_controller.dart';

class FakeTranslationEngine implements TranslationEngine {
  final installed = <AppLanguage>{AppLanguage.english};
  int calls = 0;
  bool failTranslate = false;
  bool failDownload = false;
  Completer<String>? pending;
  final operations = <String>[];
  @override
  Future<bool> isInstalled(AppLanguage language) async =>
      installed.contains(language);
  @override
  Future<void> download(AppLanguage language) async {
    if (failDownload) throw StateError('offline');
    installed.add(language);
  }

  @override
  Future<void> delete(AppLanguage language) async {
    operations.add('delete');
    installed.remove(language);
  }

  @override
  Future<String> translate(String source, AppLanguage target) async {
    calls++;
    operations.add('translate-start');
    if (failTranslate) throw StateError('native inference failed');
    final result = await (pending?.future ?? Future.value('번역: $source'));
    operations.add('translate-end');
    return result;
  }

  @override
  Future<void> close() async {}
}

class MemoryTranslationCache implements TranslationCache {
  final entries = <String, (String, AppLanguage)>{};
  @override
  Future<String?> read(String key) async => entries[key]?.$1;
  @override
  Future<void> write(String key, String value, AppLanguage target) async {
    entries[key] = (value, target);
  }

  @override
  Future<void> removeLanguage(AppLanguage target) async {
    entries.removeWhere((_, v) => v.$2 == target);
  }
}

class FailingPreferences extends MemoryAppStore {
  @override
  Future<void> write(AppPreferences preferences) async {
    throw StateError('disk full');
  }
}

class UnsupportedPreferences extends MemoryAppStore {
  @override
  Future<AppPreferences> read() async =>
      throw const FormatException('unsupported language');
}

void main() {
  test('old guidance cache does not override revised wording', () async {
    const source = 'Rain is falling.';
    final cache = MemoryTranslationCache();
    final hash = sha256.convert(utf8.encode(source));
    await cache.write(
      'en:ko:guidance-v2:$hash',
      'OLD TRANSLATION',
      AppLanguage.korean,
    );
    final engine = FakeTranslationEngine()..installed.add(AppLanguage.korean);
    final service = TranslationController(engine, cache);
    final result = await service.translate(source, 'ko');
    expect(result.origin, TranslationOrigin.model);
    expect(result.text, isNot('OLD TRANSLATION'));
    expect(engine.calls, 1);
    expect(
      (await service.translate(source, 'ko')).origin,
      TranslationOrigin.cache,
    );
    service.dispose();
  });
  test(
    'unsupported stored locale starts a recoverable language choice',
    () async {
      final controller = LanguageController(UnsupportedPreferences());
      await controller.load();
      expect(controller.unsupportedPreference, isTrue);
      expect(controller.step, 0);
      expect(
        await controller.save(language: AppLanguage.chinese, step: 1),
        isTrue,
      );
      expect(controller.unsupportedPreference, isFalse);
      controller.dispose();
    },
  );
  test(
    'missing and unsupported languages preserve source without inference',
    () async {
      final engine = FakeTranslationEngine();
      final service = TranslationController(engine, MemoryTranslationCache());
      final missing = await service.translate('Clouds are present.', 'zh');
      final unsupported = await service.translate('Clouds are present.', 'xx');
      expect(missing.origin, TranslationOrigin.missingModel);
      expect(unsupported.origin, TranslationOrigin.unsupported);
      expect(missing.text, 'Clouds are present.');
      expect(engine.calls, 0);
      service.dispose();
    },
  );
  test(
    'only successful inference is cached and explicit retry bypasses cache',
    () async {
      final engine = FakeTranslationEngine()..installed.add(AppLanguage.korean);
      final cache = MemoryTranslationCache();
      final service = TranslationController(engine, cache);
      engine.failTranslate = true;
      expect(
        (await service.translate('Rain is possible.', 'ko')).origin,
        TranslationOrigin.failure,
      );
      expect(cache.entries, isEmpty);
      engine.failTranslate = false;
      expect(
        (await service.translate('Rain is possible.', 'ko')).origin,
        TranslationOrigin.model,
      );
      expect(
        (await service.translate('Rain is possible.', 'ko')).origin,
        TranslationOrigin.cache,
      );
      expect(engine.calls, 2);
      expect(
        (await service.translate(
          'Rain is possible.',
          'ko',
          bypassCache: true,
        )).origin,
        TranslationOrigin.model,
      );
      expect(engine.calls, 3);
      service.dispose();
    },
  );
  test('delete waits for native inference, removes that language cache and prevents later inference', () async {
    final engine = FakeTranslationEngine()..installed.add(AppLanguage.korean);
    final cache = MemoryTranslationCache();
    final service = TranslationController(engine, cache);
    engine.pending = Completer<String>();
    final translation = service.translate('Cloudy.', 'ko');
    await Future<void>.delayed(Duration.zero);
    final deletion = service.delete(AppLanguage.korean);
    expect(engine.operations, ['translate-start']);
    engine.pending!.complete('흐림');
    await translation;
    await deletion;
    expect(engine.operations, ['translate-start', 'translate-end', 'delete']);
    expect(cache.entries, isEmpty);
    expect(
      (await service.translate('Cloudy.', 'ko')).origin,
      TranslationOrigin.missingModel,
    );
    service.dispose();
  });
  test(
    'failed download is recoverable and never claims installation',
    () async {
      final engine = FakeTranslationEngine()..failDownload = true;
      final service = TranslationController(engine, MemoryTranslationCache());
      await service.download(AppLanguage.chinese);
      expect(service.states[AppLanguage.chinese], ModelState.failed);
      expect(engine.installed, isNot(contains(AppLanguage.chinese)));
      engine.failDownload = false;
      await service.download(AppLanguage.chinese);
      expect(service.states[AppLanguage.chinese], ModelState.installed);
      service.dispose();
    },
  );
  test('language and first-run progress survive controller recreation; failure keeps confirmed preferences', () async {
    final store = MemoryAppStore(const AppPreferences());
    final first = LanguageController(store);
    await first.save(language: AppLanguage.chinese, step: 1);
    final restored = LanguageController(store);
    await restored.load();
    expect(restored.language, AppLanguage.chinese);
    expect(restored.step, 1);
    await restored.save(step: 2);
    expect(store.value.onboardingStep, 2);
    final failed = LanguageController(
      FailingPreferences(),
      initial: const AppPreferences(onboardingStep: 2),
    );
    expect(await failed.save(language: AppLanguage.english), isFalse);
    expect(failed.language, AppLanguage.korean);
    expect(failed.step, 2);
    expect(failed.storageFailure, isTrue);
    first.dispose();
    restored.dispose();
    failed.dispose();
  });
}
