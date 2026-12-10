import 'package:flutter/material.dart';

import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'strings.dart';
import 'search_screen.dart';
import 'weather_card.dart';
import 'favorites_widgets.dart';
import '../domain/conditions_guidance.dart';
import 'guidance_card.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    required this.region,
    required this.controller,
    this.onManageFavorites,
    super.key,
  });
  final Region region;
  final VoidCallback? onManageFavorites;
  final AirQualityController controller;

  Future<void> search(BuildContext context) async {
    final next = await Navigator.of(context).push<Region>(
      MaterialPageRoute(
        builder: (_) => SearchScreen(catalog: controller.catalog),
      ),
    );
    if (next != null && context.mounted) {
      controller.select(next);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DetailScreen(
            region: next,
            controller: controller,
            onManageFavorites: onManageFavorites,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.regionName(region)),
      actions: [
        FavoriteButton(
          region.id,
          onManage: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
            onManageFavorites?.call();
          },
        ),
        IconButton(
          onPressed: () => search(context),
          icon: const Icon(Icons.search),
          tooltip: context.strings.anotherRegion,
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.strings.modelDataNotice,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    if (!controller.stateOf(region).loading &&
                        controller.stateOf(region).phase ==
                            RequestPhase.success)
                      TextButton.icon(
                        onPressed: () => controller.load(region),
                        icon: const Icon(Icons.refresh),
                        label: Text(context.strings.refresh),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (controller.storageFailed) ...[
                  Text(context.strings.storageFailure),
                  TextButton(
                    onPressed: controller.saveSelection,
                    child: Text(context.strings.saveAgain),
                  ),
                ],
                RequestContent(
                  state: controller.stateOf(region),
                  retry: () => controller.load(region),
                  anotherRegion: () => search(context),
                  home: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  success: (data) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color.alphaBlend(
                            gradeColor(data.overall).withValues(alpha: 0.10),
                            Colors.white,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: gradeColor(data.overall)
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              context.strings.currentAir,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Icon(
                              gradeIcon(data.overall),
                              size: 44,
                              color: gradeColor(data.overall),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.strings.grade(data.overall),
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: gradeColor(data.overall),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data.hasMissingValue
                                  ? context.strings.partial
                                  : context.strings.overallNote,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      WhiteCard(
                        padding: const EdgeInsets.all(16),
                        child: MetricPair(data, compact: true),
                      ),
                      const SizedBox(height: 18),
                      GuidanceCard(
                        source: conditionsGuidance(
                          data,
                          controller.stateOf(region).weather?.current,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (controller.weatherRepository != null) ...[
                        WeatherCard(
                          state: controller.stateOf(region),
                          retry: () => controller.load(region),
                        ),
                        const SizedBox(height: 18),
                      ],
                      WhiteCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ReferenceTime(data),
                            const SizedBox(height: 12),
                            Text(context.strings.gradeNote),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SourceCard(data),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const FavoritesStatus(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
