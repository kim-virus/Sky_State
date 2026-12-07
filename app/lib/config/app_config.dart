import '../domain/air_quality_repository.dart';

class AppConfig {
  const AppConfig(this.endpoint, this.weatherEndpoint);
  final Uri endpoint;
  final Uri weatherEndpoint;

  factory AppConfig.fromEnvironment() {
    return AppConfig(
      parseEndpoint(const String.fromEnvironment('API_BASE_URL')),
      parseEndpoint(const String.fromEnvironment('WEATHER_API_BASE_URL')),
    );
  }

  static Uri parseEndpoint(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.path.isEmpty ||
        uri.host.contains('replace') ||
        uri.port != 443) {
      throw const AirQualityFailure(FailureKind.configuration);
    }
    return uri;
  }
}
