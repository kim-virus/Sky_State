// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sky State';

  @override
  String get tagline => 'Check the air at your destination';

  @override
  String get defaultRegions => 'Default regions';

  @override
  String get chooseRegion => 'Select a region to load the latest data';

  @override
  String get currentAir => 'Current air quality';

  @override
  String get detail => 'Air quality details';

  @override
  String get loading => 'Loading air quality…';

  @override
  String get retry => 'Try again';

  @override
  String get noValue => 'No data';

  @override
  String get partial =>
      'Some values are missing. The overall grade is unavailable.';

  @override
  String get empty => 'No air quality data is available for the current time.';

  @override
  String get referenceTime => 'Data reference time';

  @override
  String get deviceTime => 'Device time zone';

  @override
  String get source => 'Data sources';

  @override
  String get stale =>
      'This data is over three hours old and may differ from current conditions.';

  @override
  String get gradeNote =>
      'Reference grades use Korean Ministry of Environment concentration bands. These are not the official CAI or a particulate forecast.';

  @override
  String get overallNote => 'Based on the worse of the PM10 and PM2.5 grades';

  @override
  String get modelNote =>
      'CAMS global model data at representative coordinates. Not station observations or a city-wide average.';

  @override
  String get transformNote =>
      'Concentrations are displayed to one decimal place and converted to reference grades.';

  @override
  String get linkFailed =>
      'Could not open the link. Copy the address below into your browser.';

  @override
  String get configTitle => 'Setup required';

  @override
  String get configHelp =>
      'Follow the README to set public API addresses in .env.local, then restart. Do not enter secret keys.';

  @override
  String get selectedRegion => 'Selected region';

  @override
  String get search => 'Search regions';

  @override
  String get searchHint => 'Seoul Jung-gu / 서울시 중구';

  @override
  String get searchHelp =>
      'Search Korean cities, counties and districts in Korean or English.';

  @override
  String get searchScope =>
      'Neighborhoods, street addresses and tourist attractions are outside this search scope.';

  @override
  String get searchLength => 'Enter a non-blank query of 1–50 characters.';

  @override
  String get searchResults => 'Region results';

  @override
  String get resultsLimit =>
      'Up to ten results. Include the parent city or province to narrow your search.';

  @override
  String get modelDataNotice => 'Model estimates, not observations';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noSearchResults => 'No matching regions';

  @override
  String get noSearchHelp =>
      'Check the spelling or try a city, county or district name.';

  @override
  String get catalogError => 'Could not load the region list. Restart the app.';

  @override
  String get searchSource =>
      'Place names and coordinates: GeoNames · CC BY 4.0\nCatalog dated 2026-11-03. Administrative changes may appear later.';

  @override
  String get anotherRegion => 'Search another region';

  @override
  String get backHome => 'Back to home';

  @override
  String get refresh => 'Refresh';

  @override
  String get load => 'Load data';

  @override
  String get emptyTitle => 'No air quality data';

  @override
  String get emptyHelp =>
      'Current model data is unavailable for this region. Try again later or choose another region.';

  @override
  String get networkTitle => 'Could not connect to the internet';

  @override
  String get timeoutTitle => 'Request timed out';

  @override
  String get serviceTitle => 'Service unavailable';

  @override
  String get formatTitle => 'Could not read the data';

  @override
  String get idleTitle => 'Load air quality data';

  @override
  String get weather => 'Current temperature';

  @override
  String get currentWeather => 'Current weather';

  @override
  String get weatherSource => 'Weather: Open-Meteo · CC BY 4.0';

  @override
  String get weatherNotice =>
      'Current weather is model-based, not an observation.';

  @override
  String get weatherMissing => 'No temperature data';

  @override
  String get weatherFailure => 'Could not load weather';

  @override
  String get apparentTemperature => 'Feels like';

  @override
  String get humidity => 'Humidity';

  @override
  String get forecast => '7-day weather forecast';

  @override
  String get forecastHelp =>
      'Includes today · Korea Standard Time (KST)\nSwipe to view each day.';

  @override
  String get forecastEmpty => 'No weather forecast available.';

  @override
  String get forecastFailure =>
      'Could not read the forecast. Current weather uses the reference time below.';

  @override
  String get forecastPartial => 'Some dates or forecast values are missing.';

  @override
  String get forecastNotice =>
      'Weather model predictions may change with later updates.';

  @override
  String get forecastFetchedAt => 'Forecast retrieval time';

  @override
  String get currentWeatherTime => 'Weather data reference time';

  @override
  String get today => 'Today';

  @override
  String get maximum => 'High';

  @override
  String get minimum => 'Low';

  @override
  String get storageFailure =>
      'Could not save or restore your region. A default may appear next time.';

  @override
  String get saveAgain => 'Retry saving region';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get favorites => 'Favorites';

  @override
  String get sync => 'Sync favorites';

  @override
  String get favoritesEmpty => 'No favorites yet';

  @override
  String get codeNotice =>
      'Codes expire in ten minutes and can be used once. Anyone with the code can join your list; share it only with your own device.';

  @override
  String get favoritesConfiguration =>
      'Cloud setup is required. Check Firebase settings and anonymous sign-in. Air quality remains available.';

  @override
  String get favoritesNetwork =>
      'Could not connect to the cloud. Check your connection and try again. Your existing list is retained.';

  @override
  String get favoritesPermission =>
      'Access was denied or the code expired. Check your connection. Lists with revoked access are hidden.';

  @override
  String get favoritesLimit =>
      'You can save up to twenty regions. Remove one before adding another.';

  @override
  String get favoritesInvalidCode =>
      'Enter a six-character code using uppercase letters and numbers.';

  @override
  String get favoritesExpiredCode =>
      'This code expired. Create a new code on the original device.';

  @override
  String get favoritesUsedCode =>
      'This code was already used. Create a new one on the original device.';

  @override
  String get favoritesUncertain =>
      'The server result is not confirmed yet. Check the connection to retrieve the saved result.';

  @override
  String get favoritesInvalidData =>
      'Could not read favorites. Check the app version and connection.';

  @override
  String get favoritesService =>
      'Could not complete the favorites operation. The existing list is retained; you can retry.';

  @override
  String get failureNetwork =>
      'Could not connect to the internet. Check your connection and try again.';

  @override
  String get failureTimeout =>
      'No response within ten seconds. Try again shortly.';

  @override
  String get failureService =>
      'The data service did not respond. Try again shortly.';

  @override
  String get failureInvalidData =>
      'The data format could not be read. Try again shortly.';

  @override
  String get gradeGood => 'Good';

  @override
  String get gradeModerate => 'Moderate';

  @override
  String get gradeBad => 'Poor';

  @override
  String get gradeVeryBad => 'Very poor';

  @override
  String get gradeUnknown => 'Unavailable';

  @override
  String get conditionClear => 'Clear';

  @override
  String get conditionMainlyClear => 'Mainly clear';

  @override
  String get conditionPartlyCloudy => 'Partly cloudy';

  @override
  String get conditionOvercast => 'Overcast';

  @override
  String get conditionFog => 'Fog';

  @override
  String get conditionDrizzle => 'Drizzle';

  @override
  String get conditionFreezingRain => 'Freezing rain';

  @override
  String get conditionRain => 'Rain';

  @override
  String get conditionShowers => 'Showers';

  @override
  String get conditionSnow => 'Snow';

  @override
  String get conditionSnowShowers => 'Snow showers';

  @override
  String get conditionThunderstorm => 'Thunderstorm';

  @override
  String get conditionUnknown => 'No weather data';

  @override
  String get pm10Description => 'Particles';

  @override
  String get pm25Description => 'Fine particles';

  @override
  String get loadingShort => 'Loading…';

  @override
  String get loadFailedShort => 'Could not load · Tap to retry';

  @override
  String get airMissingShort => 'No air data';

  @override
  String deleteRegion(String name) {
    return 'Delete $name';
  }

  @override
  String get searchCity => 'Search a city or region';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get connectTitle => 'Connect to another device’s list?';

  @override
  String get connectHelp =>
      'Switch to the linked list without merging or deleting your current list. Only enter a code you created.';

  @override
  String get connectedNotice =>
      'Connected. Both devices now use the same list.';

  @override
  String get syncHeadline => 'Your favorites on your other devices';

  @override
  String get anonymousHelp =>
      'No email or phone number needed. Each device has its own anonymous account; only linked accounts can access the list.';

  @override
  String get createCode => 'Create new';

  @override
  String get enterCode => 'Enter code';

  @override
  String get checkCloud => 'Check cloud connection';

  @override
  String get ownCode => 'Your list’s connection code';

  @override
  String get linkedList => 'Connected to another device’s list';

  @override
  String codeTime(String minutes, String seconds) {
    return 'Valid for ${minutes}m ${seconds}s · Usage is checked by the server';
  }

  @override
  String get expiredCode => 'Code expired. Create a new one.';

  @override
  String get codeCopied => 'Code copied.';

  @override
  String get copyCode => 'Copy code';

  @override
  String get issueCode => 'New code';

  @override
  String get newCodeHelp =>
      'A new code replaces the previous code. Devices already linked keep their access.';

  @override
  String get ownerCodeOnly =>
      'Only the device that created the list can issue new codes.';

  @override
  String get ownList => 'Return to my original list';

  @override
  String get enterOtherCode => 'Enter the other device’s code';

  @override
  String get connectionCode => 'Connection code';

  @override
  String get codeHint => '6 letters and numbers';

  @override
  String get connect => 'Connect';

  @override
  String get continueList => 'Continue with this list';

  @override
  String memberCount(String count) {
    return 'Linked anonymous accounts: $count';
  }

  @override
  String get revokeHelp =>
      'This device stays connected. Revoked devices need a new code to rejoin.';

  @override
  String get revokeTitle => 'Revoke this device’s access?';

  @override
  String get revokeBody =>
      'That anonymous account will no longer read or edit this list. The list itself is retained.';

  @override
  String revokeDevice(String suffix) {
    return 'Revoke device …$suffix';
  }

  @override
  String get anonymousLoss =>
      'Uninstalling or clearing app data can lose your anonymous account. If all linked devices are lost, email or password recovery is unavailable.';

  @override
  String get cloudWaiting =>
      'Waiting for the server. Success or failure is not confirmed yet.';

  @override
  String get cloudChecking => 'Checking with the cloud…';

  @override
  String get notice => 'Notice';

  @override
  String get checkConnection => 'Check connection';

  @override
  String get lastConfirmedList =>
      'This is the last confirmed list. Checking the latest server state.';

  @override
  String get favoritesLimitTitle => 'Favorites limit reached';

  @override
  String get favoritesLimitHelp =>
      'Save up to twenty regions. Remove one before adding another.';

  @override
  String get manageFavorites => 'Manage favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String savedCount(String count) {
    return 'Saved regions $count / 20';
  }

  @override
  String get favoritesHelp => 'Search a region and tap the heart to save it.';

  @override
  String get unknownRegion =>
      'This region is unavailable in this version. You can remove it from the list.';

  @override
  String get addRegion => 'Add a region';

  @override
  String get combinedSource =>
      'Air quality: Open-Meteo · CAMS / Temperature: Open-Meteo · CC BY 4.0';

  @override
  String get version => 'Version 1.3.1 · Regional air quality';

  @override
  String get aboutAir =>
      'Air quality: Open-Meteo · CAMS\nModel estimates, not observations';

  @override
  String get aboutWeather =>
      'Current weather and 7-day forecast: Open-Meteo\nData license: CC BY 4.0';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get changeLanguageLater => 'You can change this later in Settings.';

  @override
  String get continueButton => 'Continue';

  @override
  String get saveLanguage => 'Save language';

  @override
  String get preferencesFailed =>
      'Could not save settings. Try again. Previous settings are retained.';

  @override
  String get unsupportedLanguage =>
      'Unsupported language setting. Choose Korean, English or Simplified Chinese.';

  @override
  String get skipSync => 'Set up sync later';

  @override
  String get skipSyncHelp =>
      'You can view air and weather data now. Set up sync later in Settings.';

  @override
  String get modelManagement => 'Offline language models';

  @override
  String get modelHelp =>
      'Models translate guidance offline. New air and weather data still needs internet.';

  @override
  String get modelSize => 'About 30 MB · Actual size varies by model version';

  @override
  String get englishSource => 'English source · No separate download needed';

  @override
  String get modelChecking => 'Checking installation…';

  @override
  String get modelAbsent => 'Not installed';

  @override
  String get modelInstalled => 'Installed · Ready for offline translation';

  @override
  String get modelDownloading => 'Waiting for Wi-Fi or downloading…';

  @override
  String get modelProgressHelp =>
      'Installation is checked when the download completes. You may leave this screen.';

  @override
  String get modelDeleting => 'Deleting…';

  @override
  String get modelFailed => 'Could not complete the model operation';

  @override
  String get modelFailureHelp =>
      'Check Wi-Fi and device storage, then try again. Existing data and UI text remain available.';

  @override
  String get download => 'Download';

  @override
  String get delete => 'Delete';

  @override
  String get deleteModelTitle => 'Delete this language model?';

  @override
  String get deleteModelHelp =>
      'This also clears AI translation cache for this language. Menus and favorites stay. Download the model again to translate.';

  @override
  String get refreshModels => 'Refresh model status';

  @override
  String get guidance => 'Current conditions guide';

  @override
  String get translating => 'Translating on this device…';

  @override
  String get translationMissing =>
      'The language model is missing. Showing the English source.';

  @override
  String get translationFailed =>
      'Translation failed. The English source and existing data are retained.';

  @override
  String get translationUnsupported =>
      'Translation language unsupported. Showing the English source.';

  @override
  String get translateGoogle => 'Translate with Google';

  @override
  String get viewOriginal => 'View English source';

  @override
  String get automaticTranslation =>
      'Automatic translation by Google Translate · May contain errors.';

  @override
  String get translationSource => 'English source';

  @override
  String get translationInfo =>
      'Guidance is translated on this device using Google ML Kit. Values, units and timestamps are excluded.';

  @override
  String get translationDisclaimer =>
      'Translations are powered by Google Translate. Google disclaims express or implied warranties for translation accuracy, reliability, merchantability, fitness for a particular purpose and noninfringement.';

  @override
  String get translationPrivacy =>
      'Guidance is not sent to a translation server. Model downloads require a network connection.';

  @override
  String get monday => 'Mon';

  @override
  String get tuesday => 'Tue';

  @override
  String get wednesday => 'Wed';

  @override
  String get thursday => 'Thu';

  @override
  String get friday => 'Fri';

  @override
  String get saturday => 'Sat';

  @override
  String get sunday => 'Sun';
}
