import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/air_quality.dart';
import '../domain/air_quality_repository.dart';
import '../domain/region.dart';

typedef JsonRequest = Future<Map<String, dynamic>> Function(Uri uri);

class OpenMeteoRepository implements AirQualityRepository {
  OpenMeteoRepository(this.endpoint, {JsonRequest? request})
    : _requestOverride = request;

  final Uri endpoint;
  final JsonRequest? _requestOverride;
  final Set<HttpClient> _clients = {};
  bool _closed = false;

  @override
  Future<AirQuality> fetch(Region region) async {
    if (_closed) throw const AirQualityFailure(FailureKind.network);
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
    try {
      final json = await (_requestOverride ?? _getJson)(uri)
          .timeout(const Duration(seconds: 10));
      return parseCurrent(json);
    } on AirQualityFailure {
      rethrow;
    } on TimeoutException {
      throw const AirQualityFailure(FailureKind.timeout);
    } on SocketException {
      throw const AirQualityFailure(FailureKind.network);
    } on HandshakeException {
      throw const AirQualityFailure(FailureKind.network);
    } on HttpException {
      throw const AirQualityFailure(FailureKind.network);
    } on FormatException {
      throw const AirQualityFailure(FailureKind.invalidData);
    } catch (_) {
      throw const AirQualityFailure(FailureKind.invalidData);
    }
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    _clients.add(client);
    try {
      // Timeout includes connecting AND consuming the response body.
      return await (() async {
        final request = await client.getUrl(uri);
        request.followRedirects = false;
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close();
        if (response.statusCode != 200) {
          throw const AirQualityFailure(FailureKind.service);
        }
        final bytes = <int>[];
        await for (final chunk in response) {
          bytes.addAll(chunk);
          if (bytes.length > 1024 * 1024) {
            throw const FormatException('Response exceeds size limit');
          }
        }
        final value = jsonDecode(utf8.decode(bytes));
        if (value is! Map<String, dynamic>) {
          throw const FormatException('Expected object');
        }
        return value;
      })().timeout(const Duration(seconds: 10));
    } finally {
      _clients.remove(client);
      client.close(force: true);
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
  void close() {
    _closed = true;
    for (final client in _clients) {
      client.close(force: true);
    }
    _clients.clear();
  }
}
