import '../domain/air_quality_repository.dart';

class AppConfig {
  const AppConfig(this.endpoint);
  final Uri endpoint;

  factory AppConfig.fromEnvironment() {
    const raw = String.fromEnvironment('API_BASE_URL');
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.path.isEmpty ||
        uri.host.contains('REPLACE') ||
        uri.port != 443) {
      throw const AirQualityFailure(FailureKind.configuration);
    }
    return AppConfig(uri);
  }
}
