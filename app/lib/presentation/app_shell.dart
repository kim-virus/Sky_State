import 'package:flutter/material.dart';

import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'sync_screen.dart';
import 'navigation.dart';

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
    appBar: AppBar(title: const Text('설정')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        WhiteCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const SyncScreen()),
          ),
          child: const Row(
            children: [
              Icon(Icons.sync, color: skyBlue),
              SizedBox(width: 12),
              Expanded(child: Text('기기 간 동기화')),
              Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sky State',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              Text('버전 1.2.2 · 지역별 대기 정보'),
              SizedBox(height: 12),
              Text('대기질: Open-Meteo · CAMS\n모델 추정값이며 관측값이 아님'),
              SizedBox(height: 8),
              Text('현재 날씨·7일 예보: Open-Meteo\n자료 이용: CC BY 4.0'),
            ],
          ),
        ),
      ],
    ),
  );
}
