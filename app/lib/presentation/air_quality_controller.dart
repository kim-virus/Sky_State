import 'package:flutter/foundation.dart';

import '../domain/air_quality.dart';
import '../domain/air_quality_repository.dart';
import '../domain/region.dart';

class RegionState {
  const RegionState({this.loading = false, this.data, this.failure});
  final bool loading;
  final AirQuality? data;
  final FailureKind? failure;
}

class AirQualityController extends ChangeNotifier {
  AirQualityController(this.repository);
  final AirQualityRepository repository;
  final Map<String, RegionState> _states = {};
  final Map<String, int> _versions = {};
  bool _disposed = false;

  RegionState stateOf(Region region) =>
      _states[region.id] ?? const RegionState();

  Future<void> loadDefaults() =>
      Future.wait(Region.defaults.map(load)).then((_) {});

  Future<void> load(Region region) async {
    if (_disposed || stateOf(region).loading) return;
    final version = (_versions[region.id] ?? 0) + 1;
    _versions[region.id] = version;
    _states[region.id] = const RegionState(loading: true);
    notifyListeners();
    RegionState next;
    try {
      next = RegionState(data: await repository.fetch(region));
    } on AirQualityFailure catch (error) {
      next = RegionState(failure: error.kind);
    } catch (_) {
      next = const RegionState(failure: FailureKind.invalidData);
    }
    if (_disposed || _versions[region.id] != version) return;
    _states[region.id] = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    repository.close();
    super.dispose();
  }
}
