import 'package:flutter/material.dart';

import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'strings.dart';
import 'search_screen.dart';
import 'weather_card.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    required this.region,
    required this.controller,
    super.key,
  });
  final Region region;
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
          builder: (_) => DetailScreen(region: next, controller: controller),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(region.name),
      actions: [
        IconButton(
          onPressed: () => search(context),
          icon: const Icon(Icons.search),
          tooltip: Strings.anotherRegion,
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
                Text(
                  '${region.name} · ${Strings.detail}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(Strings.modelDataNotice),
                const SizedBox(height: 12),
                if (controller.storageFailed) ...[
                  const Text(Strings.storageFailure),
                  TextButton(
                    onPressed: controller.saveSelection,
                    child: const Text(Strings.saveAgain),
                  ),
                ],
                if (!controller.stateOf(region).loading &&
                    controller.stateOf(region).phase == RequestPhase.success)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => controller.load(region),
                      icon: const Icon(Icons.refresh),
                      label: const Text(Strings.refresh),
                    ),
                  ),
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
                        padding: const EdgeInsets.all(26),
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
                            const Text(Strings.currentAir),
                            const SizedBox(height: 8),
                            Text(data.dataNotice, textAlign: TextAlign.center),
                            const SizedBox(height: 18),
                            Icon(
                              Icons.air,
                              size: 52,
                              color: gradeColor(data.overall),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              Strings.grade(data.overall),
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: gradeColor(data.overall),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data.hasMissingValue
                                  ? Strings.partial
                                  : Strings.overallNote,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      WhiteCard(child: MetricPair(data)),
                      const SizedBox(height: 18),
                      if (controller.weatherRepository != null) ...[
                        WhiteCard(
                          child: WeatherCard(
                            state: controller.stateOf(region),
                            retry: () => controller.load(region),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      WhiteCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ReferenceTime(data),
                            const SizedBox(height: 12),
                            const Text(Strings.gradeNote),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SourceCard(data),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
