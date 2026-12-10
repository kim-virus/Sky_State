import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sky State'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Check the air at your destination'**
  String get tagline;

  /// No description provided for @defaultRegions.
  ///
  /// In en, this message translates to:
  /// **'Default regions'**
  String get defaultRegions;

  /// No description provided for @chooseRegion.
  ///
  /// In en, this message translates to:
  /// **'Select a region to load the latest data'**
  String get chooseRegion;

  /// No description provided for @currentAir.
  ///
  /// In en, this message translates to:
  /// **'Current air quality'**
  String get currentAir;

  /// No description provided for @detail.
  ///
  /// In en, this message translates to:
  /// **'Air quality details'**
  String get detail;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading air quality…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @noValue.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noValue;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Some values are missing. The overall grade is unavailable.'**
  String get partial;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'No air quality data is available for the current time.'**
  String get empty;

  /// No description provided for @referenceTime.
  ///
  /// In en, this message translates to:
  /// **'Data reference time'**
  String get referenceTime;

  /// No description provided for @deviceTime.
  ///
  /// In en, this message translates to:
  /// **'Device time zone'**
  String get deviceTime;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get source;

  /// No description provided for @stale.
  ///
  /// In en, this message translates to:
  /// **'This data is over three hours old and may differ from current conditions.'**
  String get stale;

  /// No description provided for @gradeNote.
  ///
  /// In en, this message translates to:
  /// **'Reference grades use Korean Ministry of Environment concentration bands. These are not the official CAI or a particulate forecast.'**
  String get gradeNote;

  /// No description provided for @overallNote.
  ///
  /// In en, this message translates to:
  /// **'Based on the worse of the PM10 and PM2.5 grades'**
  String get overallNote;

  /// No description provided for @modelNote.
  ///
  /// In en, this message translates to:
  /// **'CAMS global model data at representative coordinates. Not station observations or a city-wide average.'**
  String get modelNote;

  /// No description provided for @transformNote.
  ///
  /// In en, this message translates to:
  /// **'Concentrations are displayed to one decimal place and converted to reference grades.'**
  String get transformNote;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Copy the address below into your browser.'**
  String get linkFailed;

  /// No description provided for @configTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup required'**
  String get configTitle;

  /// No description provided for @configHelp.
  ///
  /// In en, this message translates to:
  /// **'Follow the README to set public API addresses in .env.local, then restart. Do not enter secret keys.'**
  String get configHelp;

  /// No description provided for @selectedRegion.
  ///
  /// In en, this message translates to:
  /// **'Selected region'**
  String get selectedRegion;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search regions'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Seoul Jung-gu / 서울시 중구'**
  String get searchHint;

  /// No description provided for @searchHelp.
  ///
  /// In en, this message translates to:
  /// **'Search Korean cities, counties and districts in Korean or English.'**
  String get searchHelp;

  /// No description provided for @searchScope.
  ///
  /// In en, this message translates to:
  /// **'Neighborhoods, street addresses and tourist attractions are outside this search scope.'**
  String get searchScope;

  /// No description provided for @searchLength.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-blank query of 1–50 characters.'**
  String get searchLength;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Region results'**
  String get searchResults;

  /// No description provided for @resultsLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to ten results. Include the parent city or province to narrow your search.'**
  String get resultsLimit;

  /// No description provided for @modelDataNotice.
  ///
  /// In en, this message translates to:
  /// **'Model estimates, not observations'**
  String get modelDataNotice;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching regions'**
  String get noSearchResults;

  /// No description provided for @noSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling or try a city, county or district name.'**
  String get noSearchHelp;

  /// No description provided for @catalogError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the region list. Restart the app.'**
  String get catalogError;

  /// No description provided for @searchSource.
  ///
  /// In en, this message translates to:
  /// **'Place names and coordinates: GeoNames · CC BY 4.0\nCatalog dated 2026-11-03. Administrative changes may appear later.'**
  String get searchSource;

  /// No description provided for @anotherRegion.
  ///
  /// In en, this message translates to:
  /// **'Search another region'**
  String get anotherRegion;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @load.
  ///
  /// In en, this message translates to:
  /// **'Load data'**
  String get load;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No air quality data'**
  String get emptyTitle;

  /// No description provided for @emptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Current model data is unavailable for this region. Try again later or choose another region.'**
  String get emptyHelp;

  /// No description provided for @networkTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the internet'**
  String get networkTitle;

  /// No description provided for @timeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Request timed out'**
  String get timeoutTitle;

  /// No description provided for @serviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Service unavailable'**
  String get serviceTitle;

  /// No description provided for @formatTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not read the data'**
  String get formatTitle;

  /// No description provided for @idleTitle.
  ///
  /// In en, this message translates to:
  /// **'Load air quality data'**
  String get idleTitle;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Current temperature'**
  String get weather;

  /// No description provided for @currentWeather.
  ///
  /// In en, this message translates to:
  /// **'Current weather'**
  String get currentWeather;

  /// No description provided for @weatherSource.
  ///
  /// In en, this message translates to:
  /// **'Weather: Open-Meteo · CC BY 4.0'**
  String get weatherSource;

  /// No description provided for @weatherNotice.
  ///
  /// In en, this message translates to:
  /// **'Current weather is model-based, not an observation.'**
  String get weatherNotice;

  /// No description provided for @weatherMissing.
  ///
  /// In en, this message translates to:
  /// **'No temperature data'**
  String get weatherMissing;

  /// No description provided for @weatherFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not load weather'**
  String get weatherFailure;

  /// No description provided for @apparentTemperature.
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get apparentTemperature;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @forecast.
  ///
  /// In en, this message translates to:
  /// **'7-day weather forecast'**
  String get forecast;

  /// No description provided for @forecastHelp.
  ///
  /// In en, this message translates to:
  /// **'Includes today · Korea Standard Time (KST)\nSwipe to view each day.'**
  String get forecastHelp;

  /// No description provided for @forecastEmpty.
  ///
  /// In en, this message translates to:
  /// **'No weather forecast available.'**
  String get forecastEmpty;

  /// No description provided for @forecastFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not read the forecast. Current weather uses the reference time below.'**
  String get forecastFailure;

  /// No description provided for @forecastPartial.
  ///
  /// In en, this message translates to:
  /// **'Some dates or forecast values are missing.'**
  String get forecastPartial;

  /// No description provided for @forecastNotice.
  ///
  /// In en, this message translates to:
  /// **'Weather model predictions may change with later updates.'**
  String get forecastNotice;

  /// No description provided for @forecastFetchedAt.
  ///
  /// In en, this message translates to:
  /// **'Forecast retrieval time'**
  String get forecastFetchedAt;

  /// No description provided for @currentWeatherTime.
  ///
  /// In en, this message translates to:
  /// **'Weather data reference time'**
  String get currentWeatherTime;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @maximum.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get maximum;

  /// No description provided for @minimum.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get minimum;

  /// No description provided for @storageFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not save or restore your region. A default may appear next time.'**
  String get storageFailure;

  /// No description provided for @saveAgain.
  ///
  /// In en, this message translates to:
  /// **'Retry saving region'**
  String get saveAgain;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync favorites'**
  String get sync;

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmpty;

  /// No description provided for @codeNotice.
  ///
  /// In en, this message translates to:
  /// **'Codes expire in ten minutes and can be used once. Anyone with the code can join your list; share it only with your own device.'**
  String get codeNotice;

  /// No description provided for @favoritesConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Cloud setup is required. Check Firebase settings and anonymous sign-in. Air quality remains available.'**
  String get favoritesConfiguration;

  /// No description provided for @favoritesNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the cloud. Check your connection and try again. Your existing list is retained.'**
  String get favoritesNetwork;

  /// No description provided for @favoritesPermission.
  ///
  /// In en, this message translates to:
  /// **'Access was denied or the code expired. Check your connection. Lists with revoked access are hidden.'**
  String get favoritesPermission;

  /// No description provided for @favoritesLimit.
  ///
  /// In en, this message translates to:
  /// **'You can save up to twenty regions. Remove one before adding another.'**
  String get favoritesLimit;

  /// No description provided for @favoritesInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a six-character code using uppercase letters and numbers.'**
  String get favoritesInvalidCode;

  /// No description provided for @favoritesExpiredCode.
  ///
  /// In en, this message translates to:
  /// **'This code expired. Create a new code on the original device.'**
  String get favoritesExpiredCode;

  /// No description provided for @favoritesUsedCode.
  ///
  /// In en, this message translates to:
  /// **'This code was already used. Create a new one on the original device.'**
  String get favoritesUsedCode;

  /// No description provided for @favoritesUncertain.
  ///
  /// In en, this message translates to:
  /// **'The server result is not confirmed yet. Check the connection to retrieve the saved result.'**
  String get favoritesUncertain;

  /// No description provided for @favoritesInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Could not read favorites. Check the app version and connection.'**
  String get favoritesInvalidData;

  /// No description provided for @favoritesService.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the favorites operation. The existing list is retained; you can retry.'**
  String get favoritesService;

  /// No description provided for @failureNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the internet. Check your connection and try again.'**
  String get failureNetwork;

  /// No description provided for @failureTimeout.
  ///
  /// In en, this message translates to:
  /// **'No response within ten seconds. Try again shortly.'**
  String get failureTimeout;

  /// No description provided for @failureService.
  ///
  /// In en, this message translates to:
  /// **'The data service did not respond. Try again shortly.'**
  String get failureService;

  /// No description provided for @failureInvalidData.
  ///
  /// In en, this message translates to:
  /// **'The data format could not be read. Try again shortly.'**
  String get failureInvalidData;

  /// No description provided for @gradeGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get gradeGood;

  /// No description provided for @gradeModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get gradeModerate;

  /// No description provided for @gradeBad.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get gradeBad;

  /// No description provided for @gradeVeryBad.
  ///
  /// In en, this message translates to:
  /// **'Very poor'**
  String get gradeVeryBad;

  /// No description provided for @gradeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get gradeUnknown;

  /// No description provided for @conditionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get conditionClear;

  /// No description provided for @conditionMainlyClear.
  ///
  /// In en, this message translates to:
  /// **'Mainly clear'**
  String get conditionMainlyClear;

  /// No description provided for @conditionPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get conditionPartlyCloudy;

  /// No description provided for @conditionOvercast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get conditionOvercast;

  /// No description provided for @conditionFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get conditionFog;

  /// No description provided for @conditionDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get conditionDrizzle;

  /// No description provided for @conditionFreezingRain.
  ///
  /// In en, this message translates to:
  /// **'Freezing rain'**
  String get conditionFreezingRain;

  /// No description provided for @conditionRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get conditionRain;

  /// No description provided for @conditionShowers.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get conditionShowers;

  /// No description provided for @conditionSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get conditionSnow;

  /// No description provided for @conditionSnowShowers.
  ///
  /// In en, this message translates to:
  /// **'Snow showers'**
  String get conditionSnowShowers;

  /// No description provided for @conditionThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get conditionThunderstorm;

  /// No description provided for @conditionUnknown.
  ///
  /// In en, this message translates to:
  /// **'No weather data'**
  String get conditionUnknown;

  /// No description provided for @pm10Description.
  ///
  /// In en, this message translates to:
  /// **'Particles'**
  String get pm10Description;

  /// No description provided for @pm25Description.
  ///
  /// In en, this message translates to:
  /// **'Fine particles'**
  String get pm25Description;

  /// No description provided for @loadingShort.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingShort;

  /// No description provided for @loadFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not load · Tap to retry'**
  String get loadFailedShort;

  /// No description provided for @airMissingShort.
  ///
  /// In en, this message translates to:
  /// **'No air data'**
  String get airMissingShort;

  /// No description provided for @deleteRegion.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteRegion(String name);

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search a city or region'**
  String get searchCity;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to another device’s list?'**
  String get connectTitle;

  /// No description provided for @connectHelp.
  ///
  /// In en, this message translates to:
  /// **'Switch to the linked list without merging or deleting your current list. Only enter a code you created.'**
  String get connectHelp;

  /// No description provided for @connectedNotice.
  ///
  /// In en, this message translates to:
  /// **'Connected. Both devices now use the same list.'**
  String get connectedNotice;

  /// No description provided for @syncHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your favorites on your other devices'**
  String get syncHeadline;

  /// No description provided for @anonymousHelp.
  ///
  /// In en, this message translates to:
  /// **'No email or phone number needed. Each device has its own anonymous account; only linked accounts can access the list.'**
  String get anonymousHelp;

  /// No description provided for @createCode.
  ///
  /// In en, this message translates to:
  /// **'Create new'**
  String get createCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get enterCode;

  /// No description provided for @checkCloud.
  ///
  /// In en, this message translates to:
  /// **'Check cloud connection'**
  String get checkCloud;

  /// No description provided for @ownCode.
  ///
  /// In en, this message translates to:
  /// **'Your list’s connection code'**
  String get ownCode;

  /// No description provided for @linkedList.
  ///
  /// In en, this message translates to:
  /// **'Connected to another device’s list'**
  String get linkedList;

  /// No description provided for @codeTime.
  ///
  /// In en, this message translates to:
  /// **'Valid for {minutes}m {seconds}s · Usage is checked by the server'**
  String codeTime(String minutes, String seconds);

  /// No description provided for @expiredCode.
  ///
  /// In en, this message translates to:
  /// **'Code expired. Create a new one.'**
  String get expiredCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get codeCopied;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @issueCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get issueCode;

  /// No description provided for @newCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'A new code replaces the previous code. Devices already linked keep their access.'**
  String get newCodeHelp;

  /// No description provided for @ownerCodeOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the device that created the list can issue new codes.'**
  String get ownerCodeOnly;

  /// No description provided for @ownList.
  ///
  /// In en, this message translates to:
  /// **'Return to my original list'**
  String get ownList;

  /// No description provided for @enterOtherCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the other device’s code'**
  String get enterOtherCode;

  /// No description provided for @connectionCode.
  ///
  /// In en, this message translates to:
  /// **'Connection code'**
  String get connectionCode;

  /// No description provided for @codeHint.
  ///
  /// In en, this message translates to:
  /// **'6 letters and numbers'**
  String get codeHint;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @continueList.
  ///
  /// In en, this message translates to:
  /// **'Continue with this list'**
  String get continueList;

  /// No description provided for @memberCount.
  ///
  /// In en, this message translates to:
  /// **'Linked anonymous accounts: {count}'**
  String memberCount(String count);

  /// No description provided for @revokeHelp.
  ///
  /// In en, this message translates to:
  /// **'This device stays connected. Revoked devices need a new code to rejoin.'**
  String get revokeHelp;

  /// No description provided for @revokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke this device’s access?'**
  String get revokeTitle;

  /// No description provided for @revokeBody.
  ///
  /// In en, this message translates to:
  /// **'That anonymous account will no longer read or edit this list. The list itself is retained.'**
  String get revokeBody;

  /// No description provided for @revokeDevice.
  ///
  /// In en, this message translates to:
  /// **'Revoke device …{suffix}'**
  String revokeDevice(String suffix);

  /// No description provided for @anonymousLoss.
  ///
  /// In en, this message translates to:
  /// **'Uninstalling or clearing app data can lose your anonymous account. If all linked devices are lost, email or password recovery is unavailable.'**
  String get anonymousLoss;

  /// No description provided for @cloudWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the server. Success or failure is not confirmed yet.'**
  String get cloudWaiting;

  /// No description provided for @cloudChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking with the cloud…'**
  String get cloudChecking;

  /// No description provided for @notice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get notice;

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Check connection'**
  String get checkConnection;

  /// No description provided for @lastConfirmedList.
  ///
  /// In en, this message translates to:
  /// **'This is the last confirmed list. Checking the latest server state.'**
  String get lastConfirmedList;

  /// No description provided for @favoritesLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites limit reached'**
  String get favoritesLimitTitle;

  /// No description provided for @favoritesLimitHelp.
  ///
  /// In en, this message translates to:
  /// **'Save up to twenty regions. Remove one before adding another.'**
  String get favoritesLimitHelp;

  /// No description provided for @manageFavorites.
  ///
  /// In en, this message translates to:
  /// **'Manage favorites'**
  String get manageFavorites;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @savedCount.
  ///
  /// In en, this message translates to:
  /// **'Saved regions {count} / 20'**
  String savedCount(String count);

  /// No description provided for @favoritesHelp.
  ///
  /// In en, this message translates to:
  /// **'Search a region and tap the heart to save it.'**
  String get favoritesHelp;

  /// No description provided for @unknownRegion.
  ///
  /// In en, this message translates to:
  /// **'This region is unavailable in this version. You can remove it from the list.'**
  String get unknownRegion;

  /// No description provided for @addRegion.
  ///
  /// In en, this message translates to:
  /// **'Add a region'**
  String get addRegion;

  /// No description provided for @combinedSource.
  ///
  /// In en, this message translates to:
  /// **'Air quality: Open-Meteo · CAMS / Temperature: Open-Meteo · CC BY 4.0'**
  String get combinedSource;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version 1.3.1 · Regional air quality'**
  String get version;

  /// No description provided for @aboutAir.
  ///
  /// In en, this message translates to:
  /// **'Air quality: Open-Meteo · CAMS\nModel estimates, not observations'**
  String get aboutAir;

  /// No description provided for @aboutWeather.
  ///
  /// In en, this message translates to:
  /// **'Current weather and 7-day forecast: Open-Meteo\nData license: CC BY 4.0'**
  String get aboutWeather;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @changeLanguageLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get changeLanguageLater;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @saveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Save language'**
  String get saveLanguage;

  /// No description provided for @preferencesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings. Try again. Previous settings are retained.'**
  String get preferencesFailed;

  /// No description provided for @unsupportedLanguage.
  ///
  /// In en, this message translates to:
  /// **'Unsupported language setting. Choose Korean, English or Simplified Chinese.'**
  String get unsupportedLanguage;

  /// No description provided for @skipSync.
  ///
  /// In en, this message translates to:
  /// **'Set up sync later'**
  String get skipSync;

  /// No description provided for @skipSyncHelp.
  ///
  /// In en, this message translates to:
  /// **'You can view air and weather data now. Set up sync later in Settings.'**
  String get skipSyncHelp;

  /// No description provided for @modelManagement.
  ///
  /// In en, this message translates to:
  /// **'Offline language models'**
  String get modelManagement;

  /// No description provided for @modelHelp.
  ///
  /// In en, this message translates to:
  /// **'Models translate guidance offline. New air and weather data still needs internet.'**
  String get modelHelp;

  /// No description provided for @modelSize.
  ///
  /// In en, this message translates to:
  /// **'About 30 MB · Actual size varies by model version'**
  String get modelSize;

  /// No description provided for @englishSource.
  ///
  /// In en, this message translates to:
  /// **'English source · No separate download needed'**
  String get englishSource;

  /// No description provided for @modelChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking installation…'**
  String get modelChecking;

  /// No description provided for @modelAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get modelAbsent;

  /// No description provided for @modelInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed · Ready for offline translation'**
  String get modelInstalled;

  /// No description provided for @modelDownloading.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi or downloading…'**
  String get modelDownloading;

  /// No description provided for @modelProgressHelp.
  ///
  /// In en, this message translates to:
  /// **'Installation is checked when the download completes. You may leave this screen.'**
  String get modelProgressHelp;

  /// No description provided for @modelDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get modelDeleting;

  /// No description provided for @modelFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the model operation'**
  String get modelFailed;

  /// No description provided for @modelFailureHelp.
  ///
  /// In en, this message translates to:
  /// **'Check Wi-Fi and device storage, then try again. Existing data and UI text remain available.'**
  String get modelFailureHelp;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this language model?'**
  String get deleteModelTitle;

  /// No description provided for @deleteModelHelp.
  ///
  /// In en, this message translates to:
  /// **'This also clears AI translation cache for this language. Menus and favorites stay. Download the model again to translate.'**
  String get deleteModelHelp;

  /// No description provided for @refreshModels.
  ///
  /// In en, this message translates to:
  /// **'Refresh model status'**
  String get refreshModels;

  /// No description provided for @guidance.
  ///
  /// In en, this message translates to:
  /// **'Current conditions guide'**
  String get guidance;

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating on this device…'**
  String get translating;

  /// No description provided for @translationMissing.
  ///
  /// In en, this message translates to:
  /// **'The language model is missing. Showing the English source.'**
  String get translationMissing;

  /// No description provided for @translationFailed.
  ///
  /// In en, this message translates to:
  /// **'Translation failed. The English source and existing data are retained.'**
  String get translationFailed;

  /// No description provided for @translationUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Translation language unsupported. Showing the English source.'**
  String get translationUnsupported;

  /// No description provided for @translateGoogle.
  ///
  /// In en, this message translates to:
  /// **'Translate with Google'**
  String get translateGoogle;

  /// No description provided for @viewOriginal.
  ///
  /// In en, this message translates to:
  /// **'View English source'**
  String get viewOriginal;

  /// No description provided for @automaticTranslation.
  ///
  /// In en, this message translates to:
  /// **'Automatic translation by Google Translate · May contain errors.'**
  String get automaticTranslation;

  /// No description provided for @translationSource.
  ///
  /// In en, this message translates to:
  /// **'English source'**
  String get translationSource;

  /// No description provided for @translationInfo.
  ///
  /// In en, this message translates to:
  /// **'Guidance is translated on this device using Google ML Kit. Values, units and timestamps are excluded.'**
  String get translationInfo;

  /// No description provided for @translationDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Translations are powered by Google Translate. Google disclaims express or implied warranties for translation accuracy, reliability, merchantability, fitness for a particular purpose and noninfringement.'**
  String get translationDisclaimer;

  /// No description provided for @translationPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Guidance is not sent to a translation server. Model downloads require a network connection.'**
  String get translationPrivacy;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sunday;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
