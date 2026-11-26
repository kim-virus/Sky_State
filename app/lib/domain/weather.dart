import 'region.dart';

class CurrentWeather {
  const CurrentWeather(this.temperature, this.referenceTime);
  final double? temperature;
  final DateTime referenceTime;
}

abstract interface class WeatherRepository {
  Future<CurrentWeather> fetch(Region region);
  void close();
}
