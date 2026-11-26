import 'air_quality.dart';
import 'region.dart';

abstract interface class AirQualityRepository {
  Future<AirQuality> fetch(Region region);
  void close();
}

enum FailureKind { network, timeout, service, invalidData, configuration }

abstract interface class CancellableRepository {
  void cancel(String regionId);
}

class AirQualityFailure implements Exception {
  const AirQualityFailure(this.kind);
  final FailureKind kind;
  // Never expose URL, response body or configuration values in errors/logs.
  @override
  String toString() => 'AirQualityFailure(${kind.name})';
}
