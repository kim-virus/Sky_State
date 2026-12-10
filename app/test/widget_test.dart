import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/open_meteo_repository.dart';
import 'package:sky_state/domain/air_quality.dart';
import 'package:sky_state/domain/air_quality_repository.dart';
import 'package:sky_state/domain/region.dart';
import 'package:sky_state/main.dart';

import 'air_quality_test.dart' show fixture;

class FakeRepository implements AirQualityRepository {
  bool fail = false;
  int calls = 0;
  @override
  Future<AirQuality> fetch(Region region) async {
    calls++;
    if (fail) throw const AirQualityFailure(FailureKind.network);
    return OpenMeteoRepository.parseCurrent(fixture(pm25: null));
  }

  @override
  void close() {}
}

void main() {
  testWidgets('missing config gives instructions, never dummy values', (
    tester,
  ) async {
    await tester.pumpWidget(const SkyStateApp(repository: null));
    expect(find.text('실행 설정이 필요합니다'), findsOneWidget);
    expect(find.text('0.0'), findsNothing);
  });

  testWidgets(
    'small screen, large text, missing data and network failure remain usable',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repo = FakeRepository();
      await tester.pumpWidget(SkyStateApp(repository: repo));
      await tester.pumpAndSettle();
      expect(find.textContaining('자료 없음', findRichText: true), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('서울').first);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('서울')),
        findsOneWidget,
      );
      expect(find.text('판단 불가'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      repo.fail = true;
      await tester.tap(find.text('서울').first);
      await tester.pumpAndSettle();
      expect(find.text('다시 시도'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('다시 시도'));
      await tester.pumpAndSettle();
      final before = repo.calls;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(repo.calls, before + 1);
      expect(tester.takeException(), isNull);
    },
  );
}
