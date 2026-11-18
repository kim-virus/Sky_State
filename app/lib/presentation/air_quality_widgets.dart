import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/air_quality.dart';
import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'strings.dart';

const skyBackground = Color(0xFFE3F2FF);
const skyBlue = Color(0xFF0879D9);
const ink = Color(0xFF152A3B);

Color gradeColor(AirGrade grade) => switch (grade) {
  AirGrade.good => const Color(0xFF176A32),
  AirGrade.moderate => const Color(0xFF795900),
  AirGrade.bad => const Color(0xFFA83F00),
  AirGrade.veryBad => const Color(0xFFB42332),
  AirGrade.unknown => const Color(0xFF526174),
};

class GradeBadge extends StatelessWidget {
  const GradeBadge(this.grade, {super.key});
  final AirGrade grade;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: gradeColor(grade).withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      Strings.grade(grade),
      style: TextStyle(color: gradeColor(grade), fontWeight: FontWeight.w700),
    ),
  );
}

class WhiteCard extends StatelessWidget {
  const WhiteCard({required this.child, this.onTap, super.key});
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    ),
  );
}

class MetricPair extends StatelessWidget {
  const MetricPair(this.data, {super.key});
  final AirQuality data;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final wide =
          size.maxWidth >= 290 &&
          MediaQuery.textScalerOf(context).scale(14) < 23;
      final children = [
        _Metric('PM10', '미세먼지', data.pm10, data.pm10Grade),
        _Metric('PM2.5', '초미세먼지', data.pm25, data.pm25Grade),
      ];
      return wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: children[0]),
                const SizedBox(width: 12),
                Expanded(child: children[1]),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [children[0], const SizedBox(height: 12), children[1]],
            );
    },
  );
}

class _Metric extends StatelessWidget {
  const _Metric(this.name, this.description, this.value, this.grade);
  final String name;
  final String description;
  final double? value;
  final AirGrade grade;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFF0F7FD),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(description, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 9),
        Text(
          value?.toStringAsFixed(1) ?? Strings.noValue,
          style: TextStyle(
            fontSize: value == null ? 18 : 28,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const Text('μg/m³'),
        const SizedBox(height: 8),
        GradeBadge(grade),
      ],
    ),
  );
}

String formatTime(DateTime value) {
  final t = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  final offset = t.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final zone =
      'UTC$sign${two(offset.inMinutes.abs() ~/ 60)}:${two(offset.inMinutes.abs() % 60)}';
  return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)} ($zone)';
}

class ReferenceTime extends StatelessWidget {
  const ReferenceTime(this.data, {super.key});
  final AirQuality data;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${Strings.referenceTime}\n${formatTime(data.referenceTime)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (DateTime.now().toUtc().difference(data.referenceTime) >
          const Duration(hours: 3))
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(Strings.stale),
        ),
    ],
  );
}

class RequestContent extends StatelessWidget {
  const RequestContent({
    required this.state,
    required this.retry,
    required this.success,
    super.key,
  });
  final RegionState state;
  final VoidCallback retry;
  final Widget Function(AirQuality) success;
  @override
  Widget build(BuildContext context) {
    if (state.loading || (state.data == null && state.failure == null)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(Strings.loading),
          ],
        ),
      );
    }
    if (state.failure != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cloud_off_outlined, color: skyBlue),
          const SizedBox(height: 12),
          Text(Strings.failure(state.failure!)),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: const Text(Strings.retry),
          ),
        ],
      );
    }
    return success(state.data!);
  }
}

class RegionCard extends StatelessWidget {
  const RegionCard({
    required this.region,
    required this.state,
    required this.onSelect,
    required this.retry,
    super.key,
  });
  final Region region;
  final RegionState state;
  final VoidCallback onSelect;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => WhiteCard(
    onTap: onSelect,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                region.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const Icon(Icons.chevron_right, color: skyBlue),
          ],
        ),
        const SizedBox(height: 16),
        RequestContent(
          state: state,
          retry: retry,
          success: (data) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MetricPair(data),
              const SizedBox(height: 14),
              ReferenceTime(data),
              const SizedBox(height: 8),
              Text(
                data.sourceName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                data.dataNotice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class SourceCard extends StatelessWidget {
  const SourceCard(this.data, {super.key});
  final AirQuality data;

  Future<void> _open(BuildContext context, String url) async {
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      /* A missing browser must not crash the app. */
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(Strings.linkFailed)));
    }
  }

  @override
  Widget build(BuildContext context) => WhiteCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(Strings.source, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Text(
          data.dataNotice,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(Strings.modelNote),
        const SizedBox(height: 8),
        const Text(Strings.transformNote),
        for (final entry in {
          'Open-Meteo': data.sourceUrl,
          'CAMS · Copernicus': data.providerUrl,
          'CC BY 4.0': data.licenseUrl,
        }.entries) ...[
          TextButton(
            onPressed: () => _open(context, entry.value),
            child: Text('${entry.key} ↗'),
          ),
          SelectableText(
            entry.value,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    ),
  );
}
