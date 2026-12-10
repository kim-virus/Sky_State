import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/main.dart';
import 'package:sky_state/data/translation_store.dart';
import 'package:sky_state/domain/translation.dart';
import 'package:sky_state/presentation/guidance_card.dart';
import 'package:sky_state/presentation/language_controller.dart';
import 'package:sky_state/presentation/strings.dart';
import 'package:sky_state/presentation/translation_controller.dart';

import 'translation_test.dart';
import 'widget_test.dart' show FakeRepository;

void main() {
  testWidgets(
    'first-run back returns to language selection without clearing saved progress',
    (tester) async {
      final store = MemoryAppStore(const AppPreferences(onboardingStep: 1));
      final language = LanguageController(
        store,
        initial: const AppPreferences(onboardingStep: 1),
      );
      await tester.pumpWidget(
        SkyStateApp(repository: FakeRepository(), languageController: language),
      );
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('사용할 언어를 선택하세요'), findsOneWidget);
      expect(store.value.onboardingStep, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'first launch chooses language, permits honest deferred sync and restores home',
    (tester) async {
      final store = MemoryAppStore(const AppPreferences());
      final language = LanguageController(store);
      await tester.pumpWidget(
        SkyStateApp(repository: FakeRepository(), languageController: language),
      );
      await tester.pumpAndSettle();
      expect(find.text('사용할 언어를 선택하세요'), findsOneWidget);
      await tester.tap(find.text('English').first);
      await tester.scrollUntilVisible(
        find.byKey(const Key('language-continue')),
        150,
      );
      await tester.tap(find.byKey(const Key('language-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Sync favorites'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Set up sync later'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Set up sync later'));
      await tester.pumpAndSettle();
      expect(find.text('Search a city or region'), findsOneWidget);
      expect(store.value.onboardingStep, 2);
      await tester.pumpWidget(const SizedBox());
      final restarted = LanguageController(store);
      await restarted.load();
      await tester.pumpWidget(
        SkyStateApp(
          repository: FakeRepository(),
          languageController: restarted,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Search a city or region'), findsOneWidget);
      expect(find.text('Choose your language'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('three locales retain numeric data and small-screen layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final target in AppLanguage.values) {
      final language = LanguageController(
        MemoryAppStore(),
        initial: AppPreferences(language: target, onboardingStep: 2),
      );
      await tester.pumpWidget(
        SkyStateApp(
          key: ValueKey(target),
          repository: FakeRepository(),
          languageController: language,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('μg/m³', findRichText: true), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });
  testWidgets('late translation cannot overwrite a newly selected language', (
    tester,
  ) async {
    final engine = FakeTranslationEngine()
      ..installed.add(AppLanguage.korean)
      ..pending = Completer<String>();
    final translations = TranslationController(
      engine,
      MemoryTranslationCache(),
    );
    final language = LanguageController(MemoryAppStore());
    await tester.pumpWidget(
      TranslationScope(
        controller: translations,
        child: LanguageScope(
          controller: language,
          child: AnimatedBuilder(
            animation: language,
            builder: (_, _) => MaterialApp(
              locale: Locale(language.language.code),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const Scaffold(body: GuidanceCard(source: 'Clear skies.')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await language.save(language: AppLanguage.english);
    await tester.pump();
    engine.pending!.complete('이전 요청 결과');
    await tester.pumpAndSettle();
    expect(find.text('Clear skies.'), findsOneWidget);
    expect(find.text('이전 요청 결과'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    translations.dispose();
    language.dispose();
  });
}
