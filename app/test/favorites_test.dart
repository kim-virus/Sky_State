import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/domain/favorites.dart';
import 'package:sky_state/presentation/favorites_controller.dart';
import 'package:sky_state/presentation/favorites_widgets.dart';
import 'package:sky_state/presentation/sync_screen.dart';

class ControlledFavorites implements FavoritesRepository {
  final stream = StreamController<FavoritesSnapshot>.broadcast();
  Completer<void>? pendingSave;
  FavoritesFailureKind? fail;
  int writes = 0;
  final session = const FavoritesSession('owner', 'list-a', 'list-a');
  void emit(List<String> ids) => stream.add(
    FavoritesSnapshot(
      regionIds: List.unmodifiable(ids),
      ownerUid: 'owner',
      memberUids: ['owner', 'second'],
    ),
  );
  @override
  Future<FavoritesSession> initialize() async => session;
  @override
  Stream<FavoritesSnapshot> watch(FavoritesSession session) => stream.stream;
  @override
  Future<void> change(
    FavoritesSession session,
    String regionId,
    bool add,
  ) async {
    writes++;
    if (fail != null) throw FavoritesFailure(fail!);
    await pendingSave?.future;
  }

  @override
  Future<FavoritesSession> connect(
    FavoritesSession session,
    String code,
  ) async {
    if (fail != null) throw FavoritesFailure(fail!);
    return const FavoritesSession('owner', 'list-b', 'list-a');
  }

  @override
  Future<SyncInvite> createInvite(FavoritesSession session) async =>
      SyncInvite('ABC123', DateTime.now().add(const Duration(minutes: 10)));
  @override
  Future<SyncInvite?> readInvite(FavoritesSession session) async => null;
  @override
  Future<FavoritesSession> returnToOwnList(FavoritesSession session) async =>
      this.session;
  @override
  Future<void> revoke(FavoritesSession session, String memberUid) async {}
}

class SlowRetiringFavorites extends ControlledFavorites {
  final retirement = Completer<void>();
  late final oldStream = StreamController<FavoritesSnapshot>(
    onCancel: () => retirement.future,
  );
  @override
  Stream<FavoritesSnapshot> watch(FavoritesSession session) =>
      session.groupId == 'list-a' ? oldStream.stream : stream.stream;
}

void main() {
  test(
    'committed connection switches list while old listener retires',
    () async {
      final repo = SlowRetiringFavorites();
      final controller = FavoritesController(repo);
      await controller.initialize();
      try {
        await controller.connect('ABC123').timeout(const Duration(seconds: 1));
        expect(controller.session!.groupId, 'list-b');
        expect(controller.busy, false);
        repo.emit(['busan']);
        await Future<void>.delayed(Duration.zero);
        expect(controller.regionIds, ['busan']);
      } finally {
        repo.retirement.complete();
        controller.dispose();
        await repo.oldStream.close();
        await repo.stream.close();
      }
    },
  );
  test('20 limit, duplicate add and idempotent removal preserve input', () {
    expect(FavoritesSnapshot.changed(['seoul'], 'geonames-1835847', true), [
      'seoul',
    ]);
    expect(
      FavoritesSnapshot.changed(['busan'], 'geonames-1838519', false),
      isEmpty,
    );
    expect(FavoritesSnapshot.changed(['jeju'], 'geonames-1846265', true), [
      'jeju',
    ]);
    final original = List.generate(20, (i) => 'region-$i');
    expect(FavoritesSnapshot.changed(original, 'region-0', true), original);
    expect(
      () => FavoritesSnapshot.changed(original, 'region-20', true),
      throwsA(
        isA<FavoritesFailure>().having(
          (e) => e.kind,
          'kind',
          FavoritesFailureKind.limit,
        ),
      ),
    );
    expect(FavoritesSnapshot.changed(original, 'missing', false), original);
    expect(
      FavoritesSnapshot.changed(original, 'region-0', false),
      hasLength(19),
    );
    expect(original, hasLength(20));
  });

  test('unconfigured cloud is explicit and never pretends to save', () async {
    final controller = FavoritesController(null);
    await controller.initialize();
    expect(controller.failure, FavoritesFailureKind.configuration);
    expect(controller.session, isNull);
    expect(controller.snapshot, isNull);
    controller.dispose();
  });

  test('save waits for server confirmation, suppresses double taps, failure keeps list', () async {
    final repo = ControlledFavorites();
    final controller = FavoritesController(repo);
    await controller.initialize();
    repo.emit(['seoul']);
    await Future<void>.delayed(Duration.zero);
    repo.pendingSave = Completer<void>();
    final write = controller.change('busan', true);
    await controller.change('jeju', true);
    expect(repo.writes, 1);
    expect(controller.regionIds, ['seoul']);
    repo.pendingSave!.complete();
    await write;
    expect(controller.regionIds, ['seoul']);
    repo.emit(['seoul', 'busan']);
    await Future<void>.delayed(Duration.zero);
    expect(controller.regionIds, ['seoul', 'busan']);
    repo.fail = FavoritesFailureKind.network;
    for (var i = 0; i < 3; i++) {
      await controller.change('seoul', false);
      expect(controller.regionIds, ['seoul', 'busan']);
      expect(controller.busy, false);
      expect(controller.failure, FavoritesFailureKind.network);
    }
    controller.dispose();
    await repo.stream.close();
  });

  test(
    'failed connect preserves current group; revocation clears protected list',
    () async {
      final repo = ControlledFavorites();
      final controller = FavoritesController(repo);
      await controller.initialize();
      repo.emit(['jeju']);
      await Future<void>.delayed(Duration.zero);
      repo.fail = FavoritesFailureKind.expiredCode;
      await controller.connect('ABC123');
      expect(controller.session!.groupId, 'list-a');
      expect(controller.regionIds, ['jeju']);
      repo.stream.addError(
        const FavoritesFailure(FavoritesFailureKind.permission),
      );
      await Future<void>.delayed(Duration.zero);
      expect(controller.snapshot, isNull);
      expect(controller.invite, isNull);
      controller.dispose();
      await repo.stream.close();
    },
  );

  test('invalid format does not change list; disposed controller ignores late save', () async {
    final repo = ControlledFavorites();
    final controller = FavoritesController(repo);
    await controller.initialize();
    await controller.connect('abc');
    expect(controller.failure, FavoritesFailureKind.invalidCode);
    repo.pendingSave = Completer<void>();
    final saving = controller.change('seoul', true);
    controller.dispose();
    repo.pendingSave!.complete();
    await saving;
    await repo.stream.close();
  });

  testWidgets(
    'sync UI supports small screen and large text; failed input stays intact',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repo = ControlledFavorites();
      final controller = FavoritesController(repo);
      await controller.initialize();
      repo.emit(['seoul']);
      await tester.pump();
      await tester.pumpWidget(
        FavoritesScope(
          controller: controller,
          child: const MaterialApp(home: SyncScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('코드 입력'));
      await tester.tap(find.text('코드 입력'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(TextField),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(find.byType(TextField), 'ABC123');
      await tester.ensureVisible(find.text('연결'));
      await tester.tap(find.text('연결'));
      await tester.pumpAndSettle();
      repo.fail = FavoritesFailureKind.expiredCode;
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'ABC123',
      );
      expect(controller.session!.groupId, 'list-a');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      await repo.stream.close();
    },
  );
}
