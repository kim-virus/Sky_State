import 'package:flutter/material.dart';

import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'detail_screen.dart';
import 'strings.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.controller, super.key});
  final AirQualityController controller;

  void openRegion(BuildContext context, Region region) {
    controller.select(region);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(region: region, controller: controller),
      ),
    );
  }

  Future<void> search(BuildContext context) async {
    final region = await Navigator.of(context).push<Region>(
      MaterialPageRoute(
        builder: (_) => SearchScreen(catalog: controller.catalog),
      ),
    );
    if (region != null && context.mounted) openRegion(context, region);
  }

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
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => search(context),
                  icon: const Icon(Icons.search),
                  label: const Text(Strings.search),
                ),
                if (controller.storageFailed) ...[
                  const SizedBox(height: 12),
                  WhiteCard(
                    child: Column(
                      children: [
                        const Text(Strings.storageFailure),
                        TextButton(
                          onPressed: controller.saveSelection,
                          child: const Text(Strings.saveAgain),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  Strings.selectedRegion,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                RegionCard(
                  region: controller.selected,
                  state: controller.stateOf(controller.selected),
                  onSelect: () => openRegion(context, controller.selected),
                  retry: () => controller.load(controller.selected),
                ),
                const SizedBox(height: 24),
                Text(
                  Strings.defaultRegions,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final region in Region.defaults.where(
                  (r) => r.id != controller.selected.id,
                )) ...[
                  RegionCard(
                    key: ValueKey('region-${region.id}'),
                    region: region,
                    state: controller.stateOf(region),
                    retry: () => controller.load(region),
                    onSelect: () => openRegion(context, region),
                  ),
                  const SizedBox(height: 16),
                ],
                if (controller.stateOf(controller.selected).data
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
