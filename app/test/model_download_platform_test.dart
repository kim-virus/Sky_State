import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/mlkit_translation_engine.dart';
import 'package:sky_state/domain/translation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const plugin = MethodChannel('google_mlkit_on_device_translator');
  const network = MethodChannel('kr.skystate/model_network');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late bool installed;
  late bool wifi;
  late bool succeeds;
  late List<String> operations;

  setUp(() {
    installed = false;
    wifi = true;
    succeeds = true;
    operations = [];
    messenger.setMockMethodCallHandler(plugin, (call) async {
      final args = call.arguments as Map;
      switch (args['task']) {
        case 'check':
          return installed;
        case 'download':
          expect(args['wifi'], isTrue);
          operations.add('plugin-download');
          installed = succeeds;
          return succeeds ? 'success' : 'error';
      }
      throw StateError('Unexpected plugin call');
    });
    messenger.setMockMethodCallHandler(network, (call) async {
      if (call.method == 'wifiReady') return wifi;
      if (call.method == 'downloadModel') {
        expect((call.arguments as Map)['language'], 'ko');
        operations.add('ios-wifi-download');
        installed = succeeds;
        return succeeds;
      }
      throw StateError('Unexpected network call');
    });
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(plugin, null);
    messenger.setMockMethodCallHandler(network, null);
  });

  test(
    'iOS uses the Wi-Fi-only bridge, not the cellular-permitting plugin call',
    () async {
      await MlKitTranslationEngine(platform: TargetPlatform.iOS)
          .download(AppLanguage.korean);
      expect(operations, ['ios-wifi-download']);
    },
  );
  test('Android keeps the existing Wi-Fi-required plugin path', () async {
    await MlKitTranslationEngine(platform: TargetPlatform.android)
        .download(AppLanguage.korean);
    expect(operations, ['plugin-download']);
  });
  test('no Wi-Fi prevents starting either native download path', () async {
    wifi = false;
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      await expectLater(
        MlKitTranslationEngine(platform: platform).download(AppLanguage.korean),
        throwsStateError,
      );
    }
    expect(operations, isEmpty);
  });
  test(
    'iOS download failure propagates to the existing failure UI controller',
    () async {
      succeeds = false;
      await expectLater(
        MlKitTranslationEngine(platform: TargetPlatform.iOS)
            .download(AppLanguage.korean),
        throwsStateError,
      );
      expect(installed, isFalse);
    },
  );
  test(
    'installed language does not need a network or a second download',
    () async {
      installed = true;
      wifi = false;
      await MlKitTranslationEngine(platform: TargetPlatform.iOS)
          .download(AppLanguage.korean);
      expect(operations, isEmpty);
    },
  );
}
