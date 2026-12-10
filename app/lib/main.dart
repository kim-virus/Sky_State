import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'config/app_config.dart';
import 'config/firebase_connection.dart';
import 'data/firebase_favorites_repository.dart';
import 'data/mlkit_translation_engine.dart';
import 'data/translation_store.dart';
import 'domain/favorites.dart';
import 'domain/translation.dart';
import 'presentation/favorites_controller.dart';
import 'presentation/favorites_widgets.dart';
import 'data/open_meteo_repository.dart';
import 'data/weather_repository.dart';
import 'data/region_catalog.dart';
import 'data/region_store.dart';
import 'domain/air_quality_repository.dart';
import 'domain/weather.dart';
import 'domain/region_store.dart';
import 'presentation/air_quality_controller.dart';
import 'presentation/air_quality_widgets.dart';
import 'presentation/app_shell.dart';
import 'presentation/navigation.dart';
import 'presentation/strings.dart';
import 'presentation/language_controller.dart';
import 'presentation/language_screen.dart';
import 'presentation/model_screen.dart';
import 'presentation/sync_screen.dart';
import 'presentation/translation_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  AirQualityRepository? repository;
  WeatherRepository? weatherRepository;
  RegionCatalog? catalog;
  try {
    final config = AppConfig.fromEnvironment();
    repository = OpenMeteoRepository(config.endpoint);
    weatherRepository = OpenMeteoWeatherRepository(config.weatherEndpoint);
  } on AirQualityFailure {
    /* Missing public configuration is shown in the UI. */
  }
  try {
    catalog = await RegionCatalog.load();
  } catch (_) {
    /* Search error UI. */
  }
  final language = LanguageController(PreferencesAppStore());
  await language.load();
  final translation = TranslationController(
    MlKitTranslationEngine(),
    PreferencesTranslationCache(),
  );
  unawaited(translation.refresh());
  runApp(
    SkyStateApp(
      repository: repository,
      weatherRepository: weatherRepository,
      catalog: catalog,
      store: PreferencesRegionStore(),
      languageController: language,
      translationController: translation,
      favoritesRepository:
          FirebaseConnection.fromEnvironment() != null && catalog != null
          ? FirebaseFavoritesRepository(
              FirebaseConnection.fromEnvironment()!,
              catalog,
            )
          : null,
    ),
  );
}

class SkyStateApp extends StatefulWidget {
  const SkyStateApp({
    required this.repository,
    this.weatherRepository,
    this.catalog,
    this.store,
    this.favoritesRepository,
    this.languageController,
    this.translationController,
    super.key,
  });
  final AirQualityRepository? repository;
  final WeatherRepository? weatherRepository;
  final RegionCatalog? catalog;
  final RegionStore? store;
  final FavoritesRepository? favoritesRepository;
  final LanguageController? languageController;
  final TranslationController? translationController;
  @override
  State<SkyStateApp> createState() => _SkyStateAppState();
}

class _SkyStateAppState extends State<SkyStateApp> {
  AirQualityController? controller;
  final tabs = ValueNotifier<int>(0);
  late final FavoritesController favorites;
  late final LanguageController language;
  @override
  void initState() {
    super.initState();
    // The actual entry point always supplies a persistent preference controller.
    // The memory default keeps isolated app-shell widget tests independent of disk.
    language =
        widget.languageController ??
        LanguageController(
          MemoryAppStore(),
          initial: const AppPreferences(onboardingStep: 2),
        );
    favorites = FavoritesController(widget.favoritesRepository);
    if (language.step == 2 && widget.favoritesRepository != null) {
      unawaited(favorites.initialize());
    }
    if (widget.repository case final repository?) {
      controller = AirQualityController(
        repository,
        weatherRepository: widget.weatherRepository,
        catalog: widget.catalog,
        store: widget.store,
      )..initialize();
    }
  }

  @override
  void dispose() {
    tabs.dispose();
    controller?.dispose();
    favorites.dispose();
    language.dispose();
    widget.translationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = LanguageScope(
      controller: language,
      child: FavoritesScope(
        controller: favorites,
        child: AppNavigationScope(
          tabs: tabs,
          child: AnimatedBuilder(
            animation: language,
            builder: (context, _) => MaterialApp(
              title: 'Sky State',
              debugShowCheckedModeBanner: false,
              locale: Locale(language.language.code),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: skyBlue,
                  brightness: Brightness.light,
                ),
                scaffoldBackgroundColor: skyBackground,
                appBarTheme: const AppBarTheme(
                  backgroundColor: skyBackground,
                  foregroundColor: ink,
                  centerTitle: false,
                  scrolledUnderElevation: 0,
                  titleTextStyle: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                textTheme: const TextTheme(
                  headlineSmall: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                  titleLarge: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                  titleMedium: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                  bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: ink),
                  bodySmall: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Color(0xFF465E75),
                  ),
                ),
                filledButtonTheme: FilledButtonThemeData(
                  style: FilledButton.styleFrom(
                    backgroundColor: skyBlue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              home: Builder(builder: _home),
            ),
          ),
        ),
      ),
    );
    final translation = widget.translationController;
    return translation == null
        ? app
        : TranslationScope(controller: translation, child: app);
  }

  Widget _home(BuildContext context) {
    if (language.step == 0) return const LanguageScreen(firstRun: true);
    if (language.step == 1) {
      return SyncScreen(
        onContinue: () => language.save(step: 2),
        onBack: () => language.save(step: 0),
      );
    }
    if (controller == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sky State')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              WhiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.strings.configTitle),
                    const SizedBox(height: 12),
                    Text(context.strings.configHelp),
                  ],
                ),
              ),
              if (widget.translationController != null)
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ModelScreen(),
                    ),
                  ),
                  child: Text(context.strings.modelManagement),
                ),
            ],
          ),
        ),
      );
    }
    return AppShell(controller: controller!);
  }
}
