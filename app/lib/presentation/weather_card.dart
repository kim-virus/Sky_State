import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/weather.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'strings.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({required this.state, required this.retry, super.key});
  final RegionState state;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final report = state.weather;
    final failure = state.weatherFailure;
    if (report == null && failure == null) return const SizedBox.shrink();
    if (failure != null) {
      return WhiteCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.strings.currentWeather,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(context.strings.weatherFailure),
            Text(context.strings.failure(failure)),
            TextButton(onPressed: retry, child: Text(context.strings.retry)),
          ],
        ),
      );
    }
    final weather = report!.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.strings.currentWeather,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  WeatherSymbol(
                    code: weather.weatherCode,
                    isDay: weather.isDay,
                    size: 48,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.strings.condition(
                            conditionFor(weather.weatherCode),
                          ),
                        ),
                        Text(
                          _temperature(context, weather.temperature),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final items = [
                    _WeatherStat(
                      context.strings.apparentTemperature,
                      _temperature(context, weather.apparentTemperature),
                    ),
                    _WeatherStat(
                      context.strings.humidity,
                      weather.humidity == null
                          ? context.strings.noValue
                          : '${weather.humidity!.toStringAsFixed(0)} %',
                    ),
                  ];
                  if (constraints.maxWidth < 240 ||
                      MediaQuery.textScalerOf(context).scale(14) > 20) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        items[0],
                        const SizedBox(height: 10),
                        items[1],
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: items[0]),
                      const SizedBox(width: 10),
                      Expanded(child: items[1]),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          context.strings.forecast,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          context.strings.forecastHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        if (report.forecastFailure != null || report.forecast.isEmpty)
          WhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.forecastFailure != null
                      ? context.strings.forecastFailure
                      : context.strings.forecastEmpty,
                ),
                TextButton(
                  onPressed: retry,
                  child: Text(context.strings.retry),
                ),
              ],
            ),
          )
        else ...[
          ForecastStrip(days: report.forecast),
          if (report.forecast.length < 7 ||
              report.forecast.any((day) => day.hasMissingValue))
            Text(context.strings.forecastPartial),
        ],
        const SizedBox(height: 12),
        WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${context.strings.currentWeatherTime}\n${formatTime(weather.referenceTime)}',
              ),
              if (DateTime.now().toUtc().difference(weather.referenceTime) >
                  const Duration(hours: 3))
                Text(context.strings.stale),
              const SizedBox(height: 8),
              Text(
                '${context.strings.forecastFetchedAt}\n${formatTime(report.fetchedAt)}',
              ),
              const SizedBox(height: 12),
              Text(context.strings.weatherNotice),
              Text(context.strings.forecastNotice),
              const SizedBox(height: 8),
              Text(context.strings.weatherSource),
              const CreditLink(
                'Open-Meteo Weather API',
                'https://open-meteo.com/en/docs',
              ),
              const CreditLink(
                'CC BY 4.0',
                'https://creativecommons.org/licenses/by/4.0/',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _temperature(BuildContext context, double? value) =>
    value == null ? context.strings.noValue : '${value.toStringAsFixed(1)} °C';

class _WeatherStat extends StatelessWidget {
  const _WeatherStat(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: skyBackground,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

class ForecastStrip extends StatefulWidget {
  const ForecastStrip({required this.days, super.key});
  final List<DailyForecast> days;
  @override
  State<ForecastStrip> createState() => _ForecastStripState();
}

class _ForecastStripState extends State<ForecastStrip> {
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final korea = DateTime.now().toUtc().add(const Duration(hours: 9));
    final today = DateTime.utc(korea.year, korea.month, korea.day);
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(14) / 14,
    );
    final weekdays = context.strings.weekdays;
    return Scrollbar(
      controller: scroll,
      thumbVisibility: true,
      child: SingleChildScrollView(
        key: const Key('weather-forecast-scroll'),
        controller: scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: 14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final day in widget.days)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: 104 * scale,
                    child: WhiteCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 14,
                      ),
                      child: Column(
                        children: [
                          Text(
                            day.date == today
                                ? context.strings.today
                                : weekdays[day.date.weekday - 1],
                            style: const TextStyle(
                              color: skyBlue,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${day.date.month}/${day.date.day}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          WeatherSymbol(code: day.weatherCode, size: 28),
                          const SizedBox(height: 6),
                          Text(
                            context.strings.condition(
                              conditionFor(day.weatherCode),
                            ),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${context.strings.maximum}\n${_temperature(context, day.maximum)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${context.strings.minimum}\n${_temperature(context, day.minimum)}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class WeatherSymbol extends StatelessWidget {
  const WeatherSymbol({
    required this.code,
    this.isDay,
    this.size = 28,
    super.key,
  });
  final int? code;
  final bool? isDay;
  final double size;
  @override
  Widget build(BuildContext context) {
    final condition = conditionFor(code);
    final (icon, color) = switch (condition) {
      WeatherCondition.clear || WeatherCondition.mainlyClear => (
        isDay == false ? Icons.nightlight_outlined : Icons.wb_sunny_outlined,
        isDay == false ? const Color(0xFF455A84) : const Color(0xFFD89A00),
      ),
      WeatherCondition.partlyCloudy => (Icons.wb_cloudy_outlined, skyBlue),
      WeatherCondition.overcast => (
        Icons.cloud_outlined,
        const Color(0xFF607D8B),
      ),
      WeatherCondition.fog => (Icons.foggy, const Color(0xFF607D8B)),
      WeatherCondition.drizzle ||
      WeatherCondition.rain ||
      WeatherCondition.showers ||
      WeatherCondition.freezingRain => (
        Icons.umbrella_outlined,
        const Color(0xFF1976D2),
      ),
      WeatherCondition.snow ||
      WeatherCondition.snowShowers => (Icons.ac_unit, const Color(0xFF00838F)),
      WeatherCondition.thunderstorm => (
        Icons.thunderstorm_outlined,
        const Color(0xFF6A4C93),
      ),
      WeatherCondition.unknown => (Icons.help_outline, const Color(0xFF607D8B)),
    };
    return Icon(icon, color: color, size: size);
  }
}
