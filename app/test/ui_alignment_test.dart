import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/main.dart';
import 'package:sky_state/domain/favorites.dart';

import 'favorites_test.dart' show ControlledFavorites;
import 'widget_test.dart' show FakeRepository;

void main() {
  testWidgets('sync entry success returns to home from settings tab', (
    tester,
  ) async {
    final repo = ControlledFavorites();
    await tester.pumpWidget(
      SkyStateApp(repository: FakeRepository(), favoritesRepository: repo),
    );
    await tester.pumpAndSettle();
    repo.emit(['seoul']);
    await tester.pump();
    await tester.tap(find.widgetWithText(NavigationDestination, '설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('기기 간 동기화'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('코드 입력'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'ABC123');
    await tester.ensureVisible(find.text('연결'));
    await tester.tap(find.text('연결'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('도시 또는 지역 검색'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await repo.stream.close();
  });
  testWidgets(
    'bottom navigation opens real lists/settings and returns to home',
    (tester) async {
      final repo = ControlledFavorites();
      await tester.pumpWidget(
        SkyStateApp(repository: FakeRepository(), favoritesRepository: repo),
      );
      await tester.pumpAndSettle();
      repo.emit(['seoul']);
      await tester.pump();
      await tester.tap(find.widgetWithText(NavigationDestination, '즐겨찾기'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('서울 삭제'), findsOneWidget);
      expect(find.text('저장한 지역 1 / 20'), findsOneWidget);
      repo.fail = FavoritesFailureKind.network;
      await tester.tap(find.byTooltip('서울 삭제'));
      await tester.pumpAndSettle();
      expect(repo.writes, 1);
      expect(find.textContaining('기존 목록은 유지됩니다'), findsOneWidget);
      expect(find.byTooltip('서울 삭제'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byTooltip('서울 삭제')).dy,
        lessThan(tester.getTopLeft(find.textContaining('기존 목록은 유지됩니다')).dy),
        reason:
            'The bottom failure notice must not cover the saved region row.',
      );
      await tester.tap(find.widgetWithText(NavigationDestination, '설정'));
      await tester.pumpAndSettle();
      expect(find.text('기기 간 동기화'), findsOneWidget);
      await tester.tap(find.widgetWithText(NavigationDestination, '홈'));
      await tester.pumpAndSettle();
      expect(find.text('도시 또는 지역 검색'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await repo.stream.close();
    },
  );

  testWidgets('20 item dialog cancels safely and opens favorites management', (
    tester,
  ) async {
    final repo = ControlledFavorites();
    await tester.pumpWidget(
      SkyStateApp(repository: FakeRepository(), favoritesRepository: repo),
    );
    await tester.pumpAndSettle();
    repo.emit(List.generate(20, (i) => 'saved-$i'));
    await tester.pump();
    await tester.tap(find.text('서울').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('즐겨찾기에 추가'));
    await tester.pumpAndSettle();
    expect(find.text('즐겨찾기 한도에 도달했습니다'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(repo.writes, 0);
    await tester.tap(find.byTooltip('즐겨찾기에 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('즐겨찾기 관리'));
    await tester.pumpAndSettle();
    expect(find.text('저장한 지역 20 / 20'), findsOneWidget);
    expect(repo.writes, 0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await repo.stream.close();
  });
}
