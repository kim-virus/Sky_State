import 'package:flutter/material.dart';

import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'strings.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({
    required this.state,
    required this.retry,
    this.compact = false,
    super.key,
  });
  final RegionState state;
  final VoidCallback retry;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final weather = state.weather;
    final failure = state.weatherFailure;
    // Tests without a weather provider don't pretend to have a temperature.
    if (weather == null && failure == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(Strings.weather, style: Theme.of(context).textTheme.titleMedium),
        if (failure != null) ...[
          const Text(Strings.weatherFailure),
          Text(Strings.failure(failure)),
          TextButton(onPressed: retry, child: const Text(Strings.retry)),
        ] else ...[
          Text(
            weather!.temperature == null
                ? Strings.weatherMissing
                : '${weather.temperature!.toStringAsFixed(1)} °C',
            style: TextStyle(
              fontSize: compact ? 20 : 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${Strings.referenceTime}\n${formatTime(weather.referenceTime)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (DateTime.now().toUtc().difference(weather.referenceTime) >
              const Duration(hours: 3))
            const Text(Strings.stale),
        ],
        Text(
          Strings.weatherNotice,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          Strings.weatherSource,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (!compact) ...[
          const CreditLink(
            'Open-Meteo Weather API',
            'https://open-meteo.com/en/docs',
          ),
          const CreditLink(
            'CC BY 4.0',
            'https://creativecommons.org/licenses/by/4.0/',
          ),
        ],
      ],
    );
  }
}
