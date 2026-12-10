import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../domain/translation.dart';

/// The service serializes translation and deletion; no translator is closed in flight.
class MlKitTranslationEngine implements TranslationEngine {
  MlKitTranslationEngine({TargetPlatform? platform})
    : _platform = platform ?? defaultTargetPlatform;

  final TargetPlatform _platform;
  final _manager = OnDeviceTranslatorModelManager();
  final _translators = <AppLanguage, OnDeviceTranslator>{};
  TranslateLanguage _native(AppLanguage language) => switch (language) {
    AppLanguage.korean => TranslateLanguage.korean,
    AppLanguage.english => TranslateLanguage.english,
    AppLanguage.chinese => TranslateLanguage.chinese,
  };
  @override
  Future<bool> isInstalled(AppLanguage language) =>
      language == AppLanguage.english
      ? Future.value(true)
      : _manager.isModelDownloaded(language.code);
  @override
  Future<void> download(AppLanguage language) async {
    if (language == AppLanguage.english) return;
    if (await isInstalled(language)) return;
    // Fail promptly when offline instead of leaving the SDK waiting for Wi-Fi.
    // Android uses validated Wi-Fi; iOS checks the current network path.
    // Neither platform reads location, SSID, or a device identifier.
    if ((_platform == TargetPlatform.android ||
            _platform == TargetPlatform.iOS) &&
        await const MethodChannel('kr.skystate/model_network')
                .invokeMethod<bool>('wifiReady') !=
            true) {
      throw StateError('Validated Wi-Fi is required for model downloads');
    }
    // This plugin version ignores isWifiRequired on iOS. The native bridge
    // passes allowsCellularAccess: false to ML Kit, including after a handover.
    final success = _platform == TargetPlatform.iOS
        ? await const MethodChannel('kr.skystate/model_network')
                  .invokeMethod<bool>('downloadModel', {
                    'language': language.code,
                  }) ==
              true
        : await _manager.downloadModel(language.code, isWifiRequired: true);
    if (!success || !await isInstalled(language)) {
      throw StateError('Model unavailable');
    }
  }

  @override
  Future<void> delete(AppLanguage language) async {
    if (language == AppLanguage.english) return;
    await _translators.remove(language)?.close();
    if (!await _manager.deleteModel(language.code) ||
        await isInstalled(language)) {
      throw StateError('Model deletion failed');
    }
  }

  @override
  Future<String> translate(String source, AppLanguage target) async {
    // The plugin can auto-download. Checking here prevents silent downloads for
    // absent models; all app deletions/translation calls use the same service queue.
    if (!await isInstalled(target)) throw StateError('Model missing');
    final translator = _translators.putIfAbsent(
      target,
      () => OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: _native(target),
      ),
    );
    return translator.translateText(source);
  }

  @override
  Future<void> close() async {
    for (final translator in _translators.values) {
      await translator.close();
    }
    _translators.clear();
  }
}
