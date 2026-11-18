import 'package:flutter/material.dart';

import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'strings.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    required this.region,
    required this.controller,
    super.key,
  });
  final Region region;
  final AirQualityController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${region.name} · ${Strings.detail}')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                RequestContent(
                  state: controller.stateOf(region),
                  retry: () => controller.load(region),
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
                      WhiteCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ReferenceTime(data),
                            const SizedBox(height: 12),
                            const Text(Strings.gradeNote),
                            if (data.pm10 == null && data.pm25 == null) ...[
                              const SizedBox(height: 12),
                              const Text(Strings.empty),
                              FilledButton(
                                onPressed: () => controller.load(region),
                                child: const Text(Strings.retry),
                              ),
                            ],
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
