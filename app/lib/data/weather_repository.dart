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
  Future<WeatherReport> fetch(Region region) async {
    final uri = endpoint.replace(
      queryParameters: {
        'latitude': '${region.latitude}',
        'longitude': '${region.longitude}',
        'current': 'temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,is_day',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'temperature_unit': 'celsius',
        'timeformat': 'unixtime',
        'timezone': 'Asia/Seoul',
        'forecast_days': '7',
      },
    );
    final json = await _transport.get(uri, region.id);
    try {
      final current = parseCurrent(json);
      final fetchedAt = DateTime.now().toUtc();
      try {
        return WeatherReport(
          current: current,
          fetchedAt: fetchedAt,
          forecast: parseDaily(json),
        );
      } on FormatException {
        // A broken daily series must not discard valid current conditions.
        return WeatherReport(
          current: current,
          fetchedAt: fetchedAt,
          forecastFailure: FailureKind.invalidData,
        );
      }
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
    final time = _time(c['time']);
    if (time.isAfter(DateTime.now().toUtc().add(const Duration(minutes: 5)))) {
      throw const FormatException('Future data');
    }
    for (final entry in {
      'apparent_temperature': '°C',
      'relative_humidity_2m': '%',
      'weather_code': 'wmo code',
      'is_day': '',
    }.entries) {
      if ((c.containsKey(entry.key) || u.containsKey(entry.key)) &&
          u[entry.key] != entry.value) {
        throw const FormatException('Invalid current weather unit');
      }
    }
    final isDay = _integer(c['is_day']);
    if (isDay != null && isDay != 0 && isDay != 1) {
      throw const FormatException('Invalid day/night flag');
    }
    return CurrentWeather(
      _number(c['temperature_2m'], -100, 70),
      time,
      apparentTemperature: _number(c['apparent_temperature'], -120, 90),
      humidity: _number(c['relative_humidity_2m'], 0, 100),
      weatherCode: _integer(c['weather_code']),
      isDay: isDay == null ? null : isDay == 1,
    );
  }

  static List<DailyForecast> parseDaily(Map<String, dynamic> json) {
    final daily = json['daily'];
    if (daily == null) return const [];
    final units = json['daily_units'];
    if (daily is! Map ||
        units is! Map ||
        units['time'] != 'unixtime' ||
        units['weather_code'] != 'wmo code' ||
        units['temperature_2m_max'] != '°C' ||
        units['temperature_2m_min'] != '°C' ||
        json['utc_offset_seconds'] != 32400 ||
        json['timezone'] != 'Asia/Seoul') {
      throw const FormatException('Invalid daily forecast schema');
    }
    final times = daily['time'];
    final codes = daily['weather_code'];
    final highs = daily['temperature_2m_max'];
    final lows = daily['temperature_2m_min'];
    if (times is! List ||
        codes is! List ||
        highs is! List ||
        lows is! List ||
        times.length > 7 ||
        codes.length != times.length ||
        highs.length != times.length ||
        lows.length != times.length) {
      throw const FormatException('Mismatched daily forecast arrays');
    }
    final days = <DailyForecast>[];
    for (var i = 0; i < times.length; i++) {
      // Unix timestamps are UTC instants; daily boundaries are Korea midnight.
      final local = _time(times[i]).add(const Duration(hours: 9));
      final date = DateTime.utc(local.year, local.month, local.day);
      if (local != date ||
          (days.isNotEmpty && date.difference(days.last.date).inDays != 1)) {
        throw const FormatException('Invalid daily forecast date order');
      }
      final high = _number(highs[i], -100, 70);
      final low = _number(lows[i], -100, 70);
      if (high != null && low != null && high < low) {
        throw const FormatException('Inverted daily temperature range');
      }
      days.add(
        DailyForecast(
          date: date,
          weatherCode: _integer(codes[i]),
          maximum: high,
          minimum: low,
        ),
      );
    }
    return List.unmodifiable(days);
  }

  static double? _number(Object? raw, double min, double max) {
    if (raw == null) return null;
    if (raw is! num || !raw.isFinite || raw < min || raw > max) {
      throw const FormatException('Invalid weather value');
    }
    return raw.toDouble();
  }

  static int? _integer(Object? raw) {
    if (raw == null) return null;
    if (raw is! num ||
        !raw.isFinite ||
        raw != raw.round() ||
        raw < 0 ||
        raw > 999) {
      throw const FormatException('Invalid weather code');
    }
    return raw.toInt();
  }

  static DateTime _time(Object? raw) {
    if (raw is! num ||
        !raw.isFinite ||
        raw <= 0 ||
        raw != raw.round() ||
        raw > 8640000000000) {
      throw const FormatException('Invalid weather time');
    }
    return DateTime.fromMillisecondsSinceEpoch(raw.toInt() * 1000, isUtc: true);
  }

  @override
  void cancel(String regionId) => _transport.cancel(regionId);
  @override
  void close() => _transport.close();
}
