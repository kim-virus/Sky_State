import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'config/app_config.dart';
import 'config/firebase_connection.dart';
import 'data/firebase_favorites_repository.dart';
import 'domain/favorites.dart';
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
    // Submitted source intentionally contains no connection configuration.
  }
  try {
    catalog = await RegionCatalog.load();
  } catch (_) {
    /* Show search error in UI. */
  }
  runApp(
    SkyStateApp(
      repository: repository,
      weatherRepository: weatherRepository,
      catalog: catalog,
      store: PreferencesRegionStore(),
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
    super.key,
  });
  final AirQualityRepository? repository;
  final WeatherRepository? weatherRepository;
  final RegionCatalog? catalog;
  final RegionStore? store;
  final FavoritesRepository? favoritesRepository;
  @override
  State<SkyStateApp> createState() => _SkyStateAppState();
}

class _SkyStateAppState extends State<SkyStateApp> {
  AirQualityController? controller;
  final tabs = ValueNotifier<int>(0);
  late final FavoritesController favorites;
  @override
  void initState() {
    super.initState();
    favorites = FavoritesController(widget.favoritesRepository);
    if (widget.favoritesRepository != null) favorites.initialize();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FavoritesScope(
    controller: favorites,
    child: AppNavigationScope(
      tabs: tabs,
      child: MaterialApp(
        title: Strings.appName,
        debugShowCheckedModeBanner: false,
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
        home: controller == null
            ? Scaffold(
                appBar: AppBar(title: const Text(Strings.appName)),
                body: const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: WhiteCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(Strings.configTitle),
                          SizedBox(height: 12),
                          Text(Strings.configHelp),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : AppShell(controller: controller!),
      ),
    ),
  );
}
