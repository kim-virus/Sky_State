enum AirGrade { good, moderate, bad, veryBad, unknown }

/// Ministry of Environment concentration boundaries, applied to unrounded data.
/// This is a concentration band, not the official CAI or a daily forecast.
AirGrade gradeFor(double? value, {required bool fine}) {
  if (value == null || !value.isFinite || value < 0) {
    return AirGrade.unknown;
  }
  final limits = fine ? [15, 35, 75] : [30, 80, 150];
  if (value <= limits[0]) return AirGrade.good;
  if (value <= limits[1]) return AirGrade.moderate;
  if (value <= limits[2]) return AirGrade.bad;
  return AirGrade.veryBad;
}

class AirQuality {
  const AirQuality({
    required this.pm10,
    required this.pm25,
    required this.referenceTime,
    required this.sourceName,
    required this.sourceUrl,
    required this.dataNotice,
    required this.providerUrl,
    required this.licenseUrl,
  });

  final double? pm10;
  final double? pm25;
  final DateTime referenceTime;
  final String sourceName;
  final String sourceUrl;
  final String providerUrl;
  final String licenseUrl;
  final String dataNotice;

  AirGrade get pm10Grade => gradeFor(pm10, fine: false);
  AirGrade get pm25Grade => gradeFor(pm25, fine: true);
  bool get hasMissingValue => pm10 == null || pm25 == null;

  // Do not claim an overall healthy state when either pollutant is absent.
  AirGrade get overall => hasMissingValue
      ? AirGrade.unknown
      : (pm10Grade.index > pm25Grade.index ? pm10Grade : pm25Grade);
}
