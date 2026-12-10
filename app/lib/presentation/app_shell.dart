import 'strings.dart';

import 'package:flutter/material.dart';

import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'sync_screen.dart';
import 'navigation.dart';
import 'language_controller.dart';
import 'language_screen.dart';
import 'model_screen.dart';
import 'translation_controller.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.controller, super.key});
  final AirQualityController controller;
  @override
  Widget build(BuildContext context) {
    final tabs = AppNavigationScope.of(context)!;
    return Scaffold(
      body: switch (tabs.value) {
        0 => HomeScreen(
          controller: controller,
          onFavorites: () => tabs.value = 1,
          onSettings: () => tabs.value = 2,
        ),
        1 => FavoritesScreen(air: controller),
        _ => const _SettingsScreen(),
      },
      bottomNavigationBar: const AppNavigationBar(),
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.strings.settings)),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        WhiteCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const LanguageScreen()),
          ),
          child: Row(
            children: [
              const Icon(Icons.language, color: skyBlue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.strings.language),
                    Text(
                      LanguageScope.of(context).language.nativeName,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (TranslationScope.maybeOf(context) != null) ...[
          WhiteCard(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ModelScreen()),
            ),
            child: Row(
              children: [
                const Icon(Icons.download_outlined, color: skyBlue),
                const SizedBox(width: 12),
                Expanded(child: Text(context.strings.modelManagement)),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        WhiteCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const SyncScreen()),
          ),
          child: Row(
            children: [
              const Icon(Icons.sync, color: skyBlue),
              const SizedBox(width: 12),
              Expanded(child: Text(context.strings.sync)),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 16),
        WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sky State',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(context.strings.version),
              const SizedBox(height: 12),
              Text(context.strings.aboutAir),
              const SizedBox(height: 8),
              Text(context.strings.aboutWeather),
              const SizedBox(height: 12),
              Text(context.strings.translationInfo),
              Text(
                context.strings.translationDisclaimer,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const CreditLink(
                'Google Translate',
                'https://translate.google.com/',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
