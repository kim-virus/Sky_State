import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/data/region_catalog.dart';
import 'package:sky_state/data/open_meteo_repository.dart';
import 'package:sky_state/data/weather_repository.dart';
import 'package:sky_state/data/json_transport.dart';
import 'package:sky_state/domain/air_quality.dart';
import 'package:sky_state/domain/air_quality_repository.dart';
import 'package:sky_state/domain/region.dart';
import 'package:sky_state/domain/region_store.dart';
import 'package:sky_state/domain/weather.dart';
import 'package:sky_state/presentation/air_quality_controller.dart';
import 'package:sky_state/presentation/air_quality_widgets.dart';
import 'package:sky_state/presentation/search_screen.dart';

import 'air_quality_test.dart' show fixture;

class QueueAir implements AirQualityRepository {
  final requests = <(Region, Completer<AirQuality>)>[];
  @override
  Future<AirQuality> fetch(Region r) {
    final c = Completer<AirQuality>();
    requests.add((r, c));
    return c.future;
  }

  @override
  void close() {}
}

class MemoryStore implements RegionStore {
  String? id;
  bool fail = false;
  @override
  Future<String?> readId() async => id;
  @override
  Future<void> writeId(String next) async {
    if (fail) throw StateError('test storage failure');
    id = next;
  }
}

class ImmediateAir implements AirQualityRepository {
  ImmediateAir({this.empty = false});
  final bool empty;
  @override
  Future<AirQuality> fetch(Region r) async => OpenMeteoRepository.parseCurrent(
    fixture(pm10: empty ? null : 0, pm25: empty ? null : 0),
  );
  @override
  void close() {}
}

class FailingWeather implements WeatherRepository {
  @override
  Future<WeatherReport> fetch(Region r) async =>
      throw const AirQualityFailure(FailureKind.service);
  @override
  void close() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RegionCatalog catalog;
  setUpAll(() async => catalog = await RegionCatalog.load());

  test('Korean / English administrative names and same-name districts', () {
    final korean = catalog.search('서울시 중구');
    final english = catalog.search('Seoul Jung-gu');
    expect(korean.first.name, '서울 중구');
    expect(english.first.id, korean.first.id);
    expect(catalog.search('서울특별시중구').first.id, korean.first.id);
    expect(
      catalog.search('중구').map((r) => r.name),
      containsAll(['서울 중구', '부산 중구']),
    );
    expect(catalog.search('수원시 영통구').first.name, contains('영통구'));
    expect(catalog.search('제주시').first.name, contains('제주시'));
    expect(catalog.search('Seoul Gangnam-gu').first.name, '서울 강남구');
  });

  test(
    '1-50 characters, max 10, empty result, no neighborhood/address scope',
    () {
      expect(catalog.search('서'), isNotEmpty);
      expect(catalog.search('구').length, 10);
      expect(catalog.search(' '), isEmpty);
      expect(catalog.search('x' * 51), isEmpty);
      expect(catalog.search('zzzzzzzzzz'), isEmpty);
      expect(catalog.search('서울 강남구 역삼동'), isEmpty);
      expect(catalog.search('도쿄'), isEmpty);
      expect(
        catalog.regions.map((r) => r.id).toSet().length,
        catalog.regions.length,
      );
      expect(
        catalog.regions.every(
          (r) =>
              r.latitude >= 32 &&
              r.latitude <= 40 &&
              r.longitude >= 124 &&
              r.longitude <= 132,
        ),
        isTrue,
      );
    },
  );

  test(
    'A-B-A fast selection: late responses cannot replace the newest A',
    () async {
      final repo = QueueAir();
      final controller = AirQualityController(repo);
      final a1 = controller.select(Region.defaults[0]);
      final b = controller.select(Region.defaults[1]);
      final a2 = controller.select(Region.defaults[0]);
      repo.requests[2].$2.complete(
        OpenMeteoRepository.parseCurrent(fixture(pm10: 42)),
      );
      await a2;
      repo.requests[0].$2.complete(
        OpenMeteoRepository.parseCurrent(fixture(pm10: 99)),
      );
      repo.requests[1].$2.completeError(
        const AirQualityFailure(FailureKind.network),
      );
      await Future.wait([a1, b]);
      expect(controller.selected.id, 'seoul');
      expect(controller.stateOf(controller.selected).data!.pm10, 42);
      expect(controller.stateOf(Region.defaults[1]).phase, RequestPhase.idle);
      controller.dispose();
    },
  );

  test('empty air is a distinct phase, zero is success, weather fails independently', () async {
    final empty = AirQualityController(ImmediateAir(empty: true));
    await empty.load(Region.defaults.first);
    expect(empty.stateOf(Region.defaults.first).phase, RequestPhase.empty);
    final partial = AirQualityController(
      ImmediateAir(),
      weatherRepository: FailingWeather(),
    );
    await partial.load(Region.defaults.first);
    final state = partial.stateOf(Region.defaults.first);
    expect(state.phase, RequestPhase.success);
    expect(state.data!.pm10, 0);
    expect(state.weatherFailure, FailureKind.service);
    empty.dispose();
    partial.dispose();
  });

  test(
    'last selected search region restores without storing concentrations',
    () async {
      final store = MemoryStore();
      final c1 = AirQualityController(
        ImmediateAir(),
        store: store,
        catalog: catalog,
      );
      final district = catalog.search('서울시 중구').first;
      await c1.select(district);
      await c1.saveSelection();
      c1.dispose();
      expect(store.id, district.id);
      final c2 = AirQualityController(
        ImmediateAir(),
        store: store,
        catalog: catalog,
      );
      await c2.initialize();
      expect(c2.selected.id, district.id);
      c2.dispose();
      store.id = 'obsolete-id';
      final c3 = AirQualityController(
        ImmediateAir(),
        store: store,
        catalog: catalog,
      );
      await c3.initialize();
      expect(c3.selected.id, 'seoul');
      c3.dispose();
    },
  );

  test(
    'storage failure reports failure but selection works and retry recovers',
    () async {
      final store = MemoryStore()..fail = true;
      final c = AirQualityController(ImmediateAir(), store: store);
      await c.select(Region.defaults[1]);
      await c.saveSelection();
      expect(c.storageFailed, true);
      expect(c.selected.id, 'busan');
      store.fail = false;
      await c.saveSelection();
      expect(c.storageFailed, false);
      expect(store.id, 'busan');
      c.dispose();
    },
  );

  test('weather null differs from zero; current units/time validated; weather-only daily series requested', () async {
    Map<String, dynamic> sample(Object? temperature) => {
      'current_units': {'time': 'unixtime', 'temperature_2m': '°C'},
      'current': {'time': 1700000000, 'temperature_2m': temperature},
    };
    expect(
      OpenMeteoWeatherRepository.parseCurrent(sample(null)).temperature,
      isNull,
    );
    expect(OpenMeteoWeatherRepository.parseCurrent(sample(0)).temperature, 0);
    expect(
      OpenMeteoWeatherRepository.parseCurrent(sample(-12.3)).temperature,
      -12.3,
    );
    for (final v in ['12', double.nan, 100]) {
      expect(
        () => OpenMeteoWeatherRepository.parseCurrent(sample(v)),
        throwsFormatException,
      );
    }
    Uri? requested;
    final repo = OpenMeteoWeatherRepository(
      Uri.https('example.invalid', '/weather'),
      request: (uri) async {
        requested = uri;
        return sample(12.3);
      },
    );
    await repo.fetch(catalog.search('Seoul Jung-gu').first);
    expect(requested!.queryParameters['current'], contains('temperature_2m'));
    expect(
      requested!.queryParameters['daily'],
      'weather_code,temperature_2m_max,temperature_2m_min',
    );
    expect(requested!.queryParameters['forecast_days'], '7');
    expect(requested!.queryParameters['timezone'], 'Asia/Seoul');
    expect(requested!.queryParameters.containsKey('hourly'), false);
    repo.close();
  });

  test('transport timeout safely maps a hanging request and closes', () async {
    final transport = JsonTransport(
      request: (_) => Completer<Map<String, dynamic>>().future,
      timeout: const Duration(milliseconds: 30),
    );
    await expectLater(
      transport.get(Uri.https('example.invalid', '/'), 'a'),
      throwsA(
        isA<AirQualityFailure>().having(
          (e) => e.kind,
          'kind',
          FailureKind.timeout,
        ),
      ),
    );
    transport.close();
  });

  testWidgets(
    'exclusive state UI and retry for network / timeout / server / invalid data',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final phase in [
        RequestPhase.loading,
        RequestPhase.empty,
        RequestPhase.failure,
      ]) {
        for (final failure in FailureKind.values) {
          var retries = 0;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: RequestContent(
                    state: RegionState(phase: phase, failure: failure),
                    retry: () => retries++,
                    anotherRegion: () {},
                    home: () {},
                    success: (_) => const Text('SHOULD NOT SHOW SUCCESS'),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(find.text('SHOULD NOT SHOW SUCCESS'), findsNothing);
          if (phase == RequestPhase.loading) {
            expect(find.text('대기 정보를 불러오는 중…'), findsOneWidget);
            expect(find.text('다시 시도'), findsNothing);
          } else {
            expect(find.byType(CircularProgressIndicator), findsNothing);
            await tester.ensureVisible(find.text('다시 시도'));
            await tester.tap(find.text('다시 시도'));
            expect(retries, 1);
          }
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('search results, no-results, clear and 50-character limit', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: SearchScreen(catalog: catalog)));
    await tester.enterText(find.byType(TextField), 'Seoul Jung-gu');
    await tester.pump();
    expect(find.text('서울 중구'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.pump();
    expect(find.text('일치하는 지역이 없습니다'), findsOneWidget);
    await tester.tap(find.byTooltip('검색어 지우기'));
    await tester.pump();
    expect(find.text('일치하는 지역이 없습니다'), findsNothing);
    await tester.enterText(find.byType(TextField), 'x' * 60);
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text.length,
      50,
    );
    expect(tester.takeException(), isNull);
  });
}
