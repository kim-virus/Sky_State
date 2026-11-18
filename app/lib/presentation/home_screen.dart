import 'package:flutter/material.dart';

import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'detail_screen.dart';
import 'strings.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.controller, super.key});
  final AirQualityController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text(Strings.appName)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Text(
                  Strings.tagline,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(Strings.chooseRegion),
                const SizedBox(height: 24),
                Text(
                  Strings.defaultRegions,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final region in Region.defaults) ...[
                  RegionCard(
                    key: ValueKey('region-${region.id}'),
                    region: region,
                    state: controller.stateOf(region),
                    retry: () => controller.load(region),
                    onSelect: () {
                      controller.load(region);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DetailScreen(
                            region: region,
                            controller: controller,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                if (controller.stateOf(Region.defaults.first).data
                    case final data?)
                  SourceCard(data),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
