import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/open_meteo_repository.dart';
import 'package:sky_state/domain/air_quality.dart';
import 'package:sky_state/domain/air_quality_repository.dart';
import 'package:sky_state/domain/region.dart';
import 'package:sky_state/presentation/air_quality_controller.dart';

import 'air_quality_test.dart' show fixture;

class PendingRepository implements AirQualityRepository {
  final pending = <String, Completer<AirQuality>>{};
  bool closed = false;
  @override
  Future<AirQuality> fetch(Region region) =>
      (pending[region.id] = Completer()).future;
  @override
  void close() => closed = true;
}

void main() {
  test(
    'out-of-order results remain associated with the requested region',
    () async {
      final repo = PendingRepository();
      final controller = AirQualityController(repo);
      final seoul = Region.defaults[0];
      final busan = Region.defaults[1];
      final a = controller.load(seoul);
      final b = controller.load(busan);
      repo.pending[busan.id]!.complete(
        OpenMeteoRepository.parseCurrent(fixture(pm10: 80)),
      );
      await b;
      repo.pending[seoul.id]!.complete(
        OpenMeteoRepository.parseCurrent(fixture(pm10: 10)),
      );
      await a;
      expect(controller.stateOf(busan).data!.pm10, 80);
      expect(controller.stateOf(seoul).data!.pm10, 10);
      controller.dispose();
    },
  );

  test(
    'retry clears old results and failure never escapes to the UI',
    () async {
      final repo = PendingRepository();
      final controller = AirQualityController(repo);
      final region = Region.defaults.first;
      final first = controller.load(region);
      repo.pending[region.id]!.complete(
        OpenMeteoRepository.parseCurrent(fixture()),
      );
      await first;
      final retry = controller.load(region);
      expect(controller.stateOf(region).data, isNull);
      expect(controller.stateOf(region).loading, isTrue);
      repo.pending[region.id]!.completeError(
        const AirQualityFailure(FailureKind.timeout),
      );
      await retry;
      expect(controller.stateOf(region).failure, FailureKind.timeout);
      expect(controller.stateOf(region).loading, isFalse);
      controller.dispose();
    },
  );

  test('disposal prevents late request notifications', () async {
    final repo = PendingRepository();
    final controller = AirQualityController(repo);
    final request = controller.load(Region.defaults.first);
    controller.dispose();
    repo.pending.values.single.complete(
      OpenMeteoRepository.parseCurrent(fixture()),
    );
    await request;
    expect(repo.closed, isTrue);
  });
}
