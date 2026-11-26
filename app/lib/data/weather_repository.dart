import '../domain/air_quality_repository.dart';
import '../domain/region.dart';
import '../domain/weather.dart';
import 'json_transport.dart';

class OpenMeteoWeatherRepository
    implements WeatherRepository, CancellableRepository {
  OpenMeteoWeatherRepository(this.endpoint, {JsonRequest? request})
    : _transport = JsonTransport(request: request);
  final Uri endpoint;
  final JsonTransport _transport;

  @override
  Future<CurrentWeather> fetch(Region region) async {
    final uri = endpoint.replace(
      queryParameters: {
        'latitude': '${region.latitude}',
        'longitude': '${region.longitude}',
        'current': 'temperature_2m',
        'temperature_unit': 'celsius',
        'timeformat': 'unixtime',
        'timezone': 'GMT',
        'forecast_days': '1',
      },
    );
    final json = await _transport.get(uri, region.id);
    try {
      return parseCurrent(json);
    } catch (_) {
      throw const AirQualityFailure(FailureKind.invalidData);
    }
  }

  static CurrentWeather parseCurrent(Map<String, dynamic> json) {
    final c = json['current'];
    final u = json['current_units'];
    if (c is! Map ||
        u is! Map ||
        u['time'] != 'unixtime' ||
        u['temperature_2m'] != '°C') {
      throw const FormatException('Invalid weather schema');
    }
    final rawTime = c['time'];
    if (rawTime is! num ||
        !rawTime.isFinite ||
        rawTime <= 0 ||
        rawTime != rawTime.round()) {
      throw const FormatException('Invalid weather time');
    }
    final time = DateTime.fromMillisecondsSinceEpoch(
      rawTime.toInt() * 1000,
      isUtc: true,
    );
    if (time.isAfter(DateTime.now().toUtc().add(const Duration(minutes: 5)))) {
      throw const FormatException('Future data');
    }
    final value = c['temperature_2m'];
    if (value != null &&
        (value is! num || !value.isFinite || value < -100 || value > 70)) {
      throw const FormatException('Invalid temperature');
    }
    return CurrentWeather((value as num?)?.toDouble(), time);
  }

  @override
  void cancel(String regionId) => _transport.cancel(regionId);
  @override
  void close() => _transport.close();
}
