import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/air_quality.dart';
import '../domain/region.dart';
import '../domain/air_quality_repository.dart';
import 'air_quality_controller.dart';
import 'strings.dart';

const skyBackground = Color(0xFFE3F2FF);
const skyBlue = Color(0xFF198CF4);
const ink = Color(0xFF152A3B);

Color gradeColor(AirGrade grade) => switch (grade) {
  AirGrade.good => const Color(0xFF176A32),
  AirGrade.moderate => const Color(0xFF795900),
  AirGrade.bad => const Color(0xFFA83F00),
  AirGrade.veryBad => const Color(0xFFB42332),
  AirGrade.unknown => const Color(0xFF526174),
};

IconData gradeIcon(AirGrade grade) => switch (grade) {
  AirGrade.good => Icons.eco_outlined,
  AirGrade.moderate => Icons.sentiment_neutral,
  AirGrade.bad => Icons.warning_amber_rounded,
  AirGrade.veryBad => Icons.dangerous_outlined,
  AirGrade.unknown => Icons.help_outline,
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
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(gradeIcon(grade), size: 16, color: gradeColor(grade)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            context.strings.grade(grade),
            style: TextStyle(
              color: gradeColor(grade),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class WhiteCard extends StatelessWidget {
  const WhiteCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class MetricPair extends StatelessWidget {
  const MetricPair(this.data, {this.compact = false, super.key});
  final AirQuality data;
  final bool compact;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final wide =
          size.maxWidth >= 230 &&
          MediaQuery.textScalerOf(context).scale(14) < 23;
      final children = [
        _Metric(
          'PM10',
          context.strings.pm10Description,
          data.pm10,
          data.pm10Grade,
          compact: compact,
        ),
        _Metric(
          'PM2.5',
          context.strings.pm25Description,
          data.pm25,
          data.pm25Grade,
          compact: compact,
        ),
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
  const _Metric(
    this.name,
    this.description,
    this.value,
    this.grade, {
    this.compact = false,
  });
  final String name;
  final String description;
  final double? value;
  final AirGrade grade;
  final bool compact;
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
        Text(
          compact ? '$name · $description' : name,
          style: TextStyle(
            fontSize: compact ? 12 : null,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (!compact)
          Text(description, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        if (compact) ...[
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value?.toStringAsFixed(1) ?? context.strings.noValue,
                  style: TextStyle(
                    fontSize: value == null ? 16 : 22,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const TextSpan(text: ' μg/m³', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '● ${context.strings.grade(grade)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: gradeColor(grade),
            ),
          ),
        ] else ...[
          Text(
            value?.toStringAsFixed(1) ?? context.strings.noValue,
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
        '${context.strings.referenceTime}\n${formatTime(data.referenceTime)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (DateTime.now().toUtc().difference(data.referenceTime) >
          const Duration(hours: 3))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(context.strings.stale),
        ),
    ],
  );
}

class RequestContent extends StatelessWidget {
  const RequestContent({
    required this.state,
    required this.retry,
    required this.success,
    this.anotherRegion,
    this.home,
    super.key,
  });
  final RegionState state;
  final VoidCallback retry;
  final Widget Function(AirQuality) success;
  final VoidCallback? anotherRegion;
  final VoidCallback? home;
  @override
  Widget build(BuildContext context) {
    if (state.phase == RequestPhase.loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const WhiteCard(
            child: Column(
              children: [
                SizedBox(height: 8),
                _Skeleton(),
                SizedBox(height: 18),
                CircleAvatar(radius: 28, backgroundColor: Color(0xFFE0E8EF)),
                SizedBox(height: 18),
                _Skeleton(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Center(child: Text(context.strings.loading)),
          ),
          const Row(
            children: [
              Expanded(child: WhiteCard(child: _Skeleton())),
              SizedBox(width: 12),
              Expanded(child: WhiteCard(child: _Skeleton())),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: WhiteCard(child: _Skeleton())),
              SizedBox(width: 12),
              Expanded(child: WhiteCard(child: _Skeleton())),
            ],
          ),
        ],
      );
    }

    if (state.phase == RequestPhase.empty) {
      return StatusPanel(
        icon: Icons.cloud_outlined,
        title: context.strings.emptyTitle,
        message: context.strings.emptyHelp,
        primaryLabel: context.strings.retry,
        primary: retry,
        secondaryLabel: context.strings.anotherRegion,
        secondary: anotherRegion,
      );
    }
    if (state.phase == RequestPhase.failure) {
      final kind = state.failure!;
      return StatusPanel(
        icon: kind == FailureKind.timeout
            ? Icons.timer_outlined
            : Icons.cloud_off_outlined,
        title: context.strings.failureTitle(kind),
        message: context.strings.failure(kind),
        primaryLabel: context.strings.retry,
        primary: retry,
        secondaryLabel: kind == FailureKind.timeout
            ? context.strings.backHome
            : context.strings.anotherRegion,
        secondary: kind == FailureKind.timeout ? home : anotherRegion,
      );
    }
    if (state.phase == RequestPhase.idle) {
      return StatusPanel(
        icon: Icons.air,
        title: context.strings.idleTitle,
        message: context.strings.chooseRegion,
        primaryLabel: context.strings.load,
        primary: retry,
      );
    }
    return success(state.data!);
  }
}

/// Compact comparison row (UI-02/UI-04), with full values in detail.
class RegionCard extends StatelessWidget {
  const RegionCard({
    required this.region,
    required this.state,
    required this.onSelect,
    required this.retry,
    this.onDelete,
    this.featured = false,
    super.key,
  });
  final Region region;
  final RegionState state;
  final VoidCallback onSelect;
  final VoidCallback retry;
  final VoidCallback? onDelete;
  final bool featured;
  @override
  Widget build(BuildContext context) {
    final data = state.data;
    final temperature = state.weather?.current.temperature;
    final compact = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.regionName(region),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 3),
        if (state.loading)
          Text(context.strings.loadingShort)
        else if (data != null)
          Text(
            'PM2.5: ${data.pm25?.toStringAsFixed(1) ?? context.strings.noValue} μg/m³'
            '${temperature == null ? '' : ' · ${temperature.toStringAsFixed(1)} °C'}',
            style: Theme.of(context).textTheme.bodySmall,
          )
        else
          Text(
            state.phase == RequestPhase.failure
                ? context.strings.loadFailedShort
                : context.strings.airMissingShort,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
    return WhiteCard(
      onTap: onSelect,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final narrow =
                  box.maxWidth < 230 ||
                  MediaQuery.textScalerOf(context).scale(14) > 20;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      tooltip: context.strings.deleteRegion(
                        context.regionName(region),
                      ),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFF465E75),
                      ),
                    ),
                  Expanded(
                    child: featured
                        ? Text(
                            context.regionName(region),
                            style: Theme.of(context).textTheme.titleLarge,
                          )
                        : compact,
                  ),
                  if (!narrow && data != null) ...[
                    const SizedBox(width: 8),
                    GradeBadge(data.overall),
                  ],
                ],
              );
            },
          ),
          if (featured) ...[
            const SizedBox(height: 14),
            if (data != null) ...[
              MetricPair(data, compact: true),
              const SizedBox(height: 12),
              ReferenceTime(data),
              Text(
                data.sourceName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else if (state.loading)
              const LinearProgressIndicator()
            else
              TextButton(onPressed: retry, child: Text(context.strings.retry)),
          ],
          if (data != null && !featured)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${context.strings.grade(data.overall)} · ${context.strings.referenceTime} ${formatTime(data.referenceTime)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class SourceCard extends StatelessWidget {
  const SourceCard(this.data, {super.key});
  final AirQuality data;

  Future<void> _open(BuildContext context, String url) async {
    try {
      if (await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      /* A missing browser must not crash the app. */
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.strings.linkFailed)));
    }
  }

  @override
  Widget build(BuildContext context) => WhiteCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.strings.source,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Text(
          context.strings.modelDataNotice,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(context.strings.modelNote),
        const SizedBox(height: 8),
        Text(context.strings.transformNote),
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

class _Skeleton extends StatelessWidget {
  const _Skeleton();
  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    decoration: BoxDecoration(
      color: const Color(0xFFEAF0F5),
      borderRadius: BorderRadius.circular(12),
    ),
  );
}

class StatusPanel extends StatelessWidget {
  const StatusPanel({
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.primary,
    this.secondaryLabel,
    this.secondary,
    super.key,
  });
  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback primary;
  final String? secondaryLabel;
  final VoidCallback? secondary;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Icon(icon, size: 52, color: skyBlue),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        FilledButton(onPressed: primary, child: Text(primaryLabel)),
        if (secondary != null) ...[
          const SizedBox(height: 12),
          OutlinedButton(onPressed: secondary, child: Text(secondaryLabel!)),
        ],
        const SizedBox(height: 12),
      ],
    ),
  );
}

class CreditLink extends StatelessWidget {
  const CreditLink(this.label, this.url, {super.key});
  final String label;
  final String url;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async {
      try {
        if (await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        )) {
          return;
        }
      } catch (_) {
        /* Missing external browser is recoverable. */
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${context.strings.linkFailed}\n$url')),
        );
      }
    },
    child: Text('$label ↗'),
  );
}
