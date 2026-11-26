import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/region_catalog.dart';
import '../domain/air_quality.dart';
import '../domain/air_quality_repository.dart';
import '../domain/region.dart';
import '../domain/region_store.dart';
import '../domain/weather.dart';

enum RequestPhase { idle, loading, success, empty, failure }

class RegionState {
  const RegionState({
    this.phase = RequestPhase.idle,
    this.data,
    this.failure,
    this.weather,
    this.weatherFailure,
  });
  final RequestPhase phase;
  final AirQuality? data;
  final FailureKind? failure;
  final CurrentWeather? weather;
  final FailureKind? weatherFailure;
  bool get loading => phase == RequestPhase.loading;
}

class AirQualityController extends ChangeNotifier {
  AirQualityController(
    this.repository, {
    this.weatherRepository,
    this.store,
    this.catalog,
  });
  final AirQualityRepository repository;
  final WeatherRepository? weatherRepository;
  final RegionStore? store;
  final RegionCatalog? catalog;
  final Map<String, RegionState> _states = {};
  final Map<String, int> _versions = {};
  bool _disposed = false;
  int _selectionVersion = 0;
  Future<void> _saveQueue = Future.value();
  Region selected = Region.defaults.first;
  bool storageFailed = false;

  RegionState stateOf(Region region) =>
      _states[region.id] ?? const RegionState();

  Future<void> initialize() async {
    final requests = loadDefaults();
    final version = _selectionVersion;
    try {
      final id = await store?.readId().timeout(const Duration(seconds: 2));
      if (!_disposed && _selectionVersion == version) {
        final restored = catalog?.findId(id);
        if (restored != null) {
          selected = restored;
          notifyListeners();
          if (!Region.defaults.any((r) => r.id == restored.id)) {
            unawaited(load(restored));
          }
        }
      }
    } catch (_) {
      if (!_disposed) {
        storageFailed = true;
        notifyListeners();
      }
    }
    await requests;
  }

  Future<void> loadDefaults() =>
      Future.wait(Region.defaults.map(load)).then((_) {});

  Future<void> select(Region region) {
    _selectionVersion++;
    final previous = selected;
    if (previous.id != region.id && stateOf(previous).loading) cancel(previous);
    selected = region;
    notifyListeners();
    unawaited(saveSelection());
    return load(region, force: true);
  }

  Future<void> saveSelection() {
    if (store == null || _disposed) return Future.value();
    final id = selected.id;
    final version = _selectionVersion;
    // Serialize writes so a slower older write cannot replace the newest ID.
    _saveQueue = _saveQueue.then((_) async {
      try {
        await store!.writeId(id);
        if (!_disposed && version == _selectionVersion) {
          storageFailed = false;
          notifyListeners();
        }
      } catch (_) {
        if (!_disposed && version == _selectionVersion) {
          storageFailed = true;
          notifyListeners();
        }
      }
    });
    return _saveQueue;
  }

  Future<void> load(Region region, {bool force = false}) async {
    if (_disposed || (!force && stateOf(region).loading)) return;
    final version = (_versions[region.id] ?? 0) + 1;
    _versions[region.id] = version;
    _states[region.id] = const RegionState(phase: RequestPhase.loading);
    notifyListeners();
    final weatherFuture = _weather(region);
    RegionState next;
    try {
      final data = await repository.fetch(region);
      final weather = await weatherFuture;
      next = RegionState(
        phase: data.pm10 == null && data.pm25 == null
            ? RequestPhase.empty
            : RequestPhase.success,
        data: data,
        weather: weather.$1,
        weatherFailure: weather.$2,
      );
    } on AirQualityFailure catch (error) {
      next = RegionState(phase: RequestPhase.failure, failure: error.kind);
      // Do not cancel a newer request for the same region.
      if (weatherRepository case final CancellableRepository cancelable
          when _versions[region.id] == version) {
        cancelable.cancel(region.id);
      }
    } catch (_) {
      next = const RegionState(
        phase: RequestPhase.failure,
        failure: FailureKind.invalidData,
      );
    }
    if (_disposed || _versions[region.id] != version) return;
    _states[region.id] = next;
    notifyListeners();
  }

  Future<(CurrentWeather?, FailureKind?)> _weather(Region r) async {
    if (weatherRepository == null) return (null, null);
    try {
      return (await weatherRepository!.fetch(r), null);
    } on AirQualityFailure catch (e) {
      return (null, e.kind);
    } catch (_) {
      return (null, FailureKind.invalidData);
    }
  }

  void cancel(Region region) {
    _versions[region.id] = (_versions[region.id] ?? 0) + 1;
    if (repository case final CancellableRepository r) r.cancel(region.id);
    if (weatherRepository case final CancellableRepository r) {
      r.cancel(region.id);
    }
    if (stateOf(region).loading) _states[region.id] = const RegionState();
  }

  @override
  void dispose() {
    _disposed = true;
    repository.close();
    weatherRepository?.close();
    super.dispose();
  }
}
