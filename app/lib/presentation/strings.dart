import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../domain/air_quality.dart';
import '../domain/air_quality_repository.dart';
import '../domain/weather.dart';
import '../domain/favorites.dart';
import '../domain/region.dart';

export '../l10n/app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get strings =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('ko'));
  String regionName(Region region) =>
      strings.localeName == 'ko' || region.englishName.isEmpty
      ? region.name
      : region.englishName;
}

extension StatusStrings on AppLocalizations {
  String grade(AirGrade grade) => switch (grade) {
    AirGrade.good => gradeGood,
    AirGrade.moderate => gradeModerate,
    AirGrade.bad => gradeBad,
    AirGrade.veryBad => gradeVeryBad,
    AirGrade.unknown => gradeUnknown,
  };
  String failureTitle(FailureKind kind) => switch (kind) {
    FailureKind.network => networkTitle,
    FailureKind.timeout => timeoutTitle,
    FailureKind.service => serviceTitle,
    FailureKind.invalidData => formatTitle,
    FailureKind.configuration => configTitle,
  };
  String failure(FailureKind kind) => switch (kind) {
    FailureKind.network => failureNetwork,
    FailureKind.timeout => failureTimeout,
    FailureKind.service => failureService,
    FailureKind.invalidData => failureInvalidData,
    FailureKind.configuration => configHelp,
  };
  String condition(WeatherCondition value) => switch (value) {
    WeatherCondition.clear => conditionClear,
    WeatherCondition.mainlyClear => conditionMainlyClear,
    WeatherCondition.partlyCloudy => conditionPartlyCloudy,
    WeatherCondition.overcast => conditionOvercast,
    WeatherCondition.fog => conditionFog,
    WeatherCondition.drizzle => conditionDrizzle,
    WeatherCondition.freezingRain => conditionFreezingRain,
    WeatherCondition.rain => conditionRain,
    WeatherCondition.showers => conditionShowers,
    WeatherCondition.snow => conditionSnow,
    WeatherCondition.snowShowers => conditionSnowShowers,
    WeatherCondition.thunderstorm => conditionThunderstorm,
    WeatherCondition.unknown => conditionUnknown,
  };
  String favoritesError(FavoritesFailureKind value) => switch (value) {
    FavoritesFailureKind.configuration => favoritesConfiguration,
    FavoritesFailureKind.network => favoritesNetwork,
    FavoritesFailureKind.permission => favoritesPermission,
    FavoritesFailureKind.limit => favoritesLimit,
    FavoritesFailureKind.invalidCode => favoritesInvalidCode,
    FavoritesFailureKind.expiredCode => favoritesExpiredCode,
    FavoritesFailureKind.usedCode => favoritesUsedCode,
    FavoritesFailureKind.uncertain => favoritesUncertain,
    FavoritesFailureKind.invalidData => favoritesInvalidData,
    FavoritesFailureKind.service => favoritesService,
  };
  List<String> get weekdays => [
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
    saturday,
    sunday,
  ];
}
