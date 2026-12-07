import 'json_transport.dart';
export 'json_transport.dart' show JsonRequest;

import '../domain/air_quality.dart';
import '../domain/air_quality_repository.dart';
import '../domain/region.dart';

class OpenMeteoRepository
    implements AirQualityRepository, CancellableRepository {
  OpenMeteoRepository(this.endpoint, {JsonRequest? request})
    : _transport = JsonTransport(request: request);

  final Uri endpoint;
  final JsonTransport _transport;

  @override
  Future<AirQuality> fetch(Region region) async {
    final uri = endpoint.replace(
      queryParameters: {
        'latitude': region.latitude.toString(),
        'longitude': region.longitude.toString(),
        'current': 'pm10,pm2_5',
        'domains': 'cams_global',
        'timeformat': 'unixtime',
        'timezone': 'GMT',
      },
    );
    final json = await _transport.get(uri, region.id);
    try {
      return parseCurrent(json);
    } catch (_) {
      throw const AirQualityFailure(FailureKind.invalidData);
    }
  }

  static AirQuality parseCurrent(Map<String, dynamic> json) {
    final current = json['current'];
    final units = json['current_units'];
    if (current is! Map || units is! Map || units['time'] != 'unixtime') {
      throw const FormatException('Invalid current schema');
    }
    for (final key in ['pm10', 'pm2_5']) {
      if (units[key] != 'μg/m³' && units[key] != 'µg/m³') {
        throw const FormatException('Unexpected concentration unit');
      }
    }
    final time = current['time'];
    if (time is! num || !time.isFinite || time <= 0 || time != time.round()) {
      throw const FormatException('Missing reference time');
    }
    final date = DateTime.fromMillisecondsSinceEpoch(
      time.toInt() * 1000,
      isUtc: true,
    );
    if (date.isAfter(DateTime.now().toUtc().add(const Duration(minutes: 5)))) {
      throw const FormatException('Future data is outside this stage');
    }
    double? concentration(Object? raw) {
      if (raw == null) return null;
      if (raw is! num || !raw.isFinite || raw < 0) {
        throw const FormatException('Invalid concentration');
      }
      return raw.toDouble();
    }

    return AirQuality(
      pm10: concentration(current['pm10']),
      pm25: concentration(current['pm2_5']),
      referenceTime: date,
      sourceName: 'Open-Meteo · CAMS',
      sourceUrl: 'https://open-meteo.com/',
      providerUrl: 'https://atmosphere.copernicus.eu/',
      licenseUrl: 'https://creativecommons.org/licenses/by/4.0/',
      dataNotice: '모델 추정값이며 관측값이 아님',
    );
  }

  @override
  void cancel(String regionId) => _transport.cancel(regionId);
  @override
  void close() => _transport.close();
}
