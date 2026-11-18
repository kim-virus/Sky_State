import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'config/app_config.dart';
import 'data/open_meteo_repository.dart';
import 'domain/air_quality_repository.dart';
import 'presentation/air_quality_controller.dart';
import 'presentation/air_quality_widgets.dart';
import 'presentation/home_screen.dart';
import 'presentation/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  AirQualityRepository? repository;
  try {
    repository = OpenMeteoRepository(AppConfig.fromEnvironment().endpoint);
  } on AirQualityFailure {
    // Submitted source intentionally contains no connection configuration.
  }
  runApp(SkyStateApp(repository: repository));
}

class SkyStateApp extends StatefulWidget {
  const SkyStateApp({required this.repository, super.key});
  final AirQualityRepository? repository;
  @override
  State<SkyStateApp> createState() => _SkyStateAppState();
}

class _SkyStateAppState extends State<SkyStateApp> {
  AirQualityController? controller;
  @override
  void initState() {
    super.initState();
    if (widget.repository case final repository?) {
      controller = AirQualityController(repository)..loadDefaults();
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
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
        : HomeScreen(controller: controller!),
  );
}
