import 'package:flutter/material.dart';

import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'detail_screen.dart';
import 'strings.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.controller,
    this.onFavorites,
    this.onSettings,
    super.key,
  });
  final AirQualityController controller;
  final VoidCallback? onFavorites;
  final VoidCallback? onSettings;

  void openRegion(BuildContext context, Region region) {
    controller.select(region);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(
          region: region,
          controller: controller,
          onManageFavorites: onFavorites,
        ),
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
    appBar: AppBar(
      title: Text(context.strings.appName),
      actions: [
        IconButton(
          onPressed: onSettings,
          tooltip: context.strings.settings,
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                WhiteCard(
                  onTap: () => search(context),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Color(0xFF465E75)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(context.strings.searchCity)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.strings.modelDataNotice,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (controller.storageFailed) ...[
                  const SizedBox(height: 12),
                  WhiteCard(
                    child: Column(
                      children: [
                        Text(context.strings.storageFailure),
                        TextButton(
                          onPressed: controller.saveSelection,
                          child: Text(context.strings.saveAgain),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                RegionCard(
                  featured: true,
                  region: controller.selected,
                  state: controller.stateOf(controller.selected),
                  onSelect: () => openRegion(context, controller.selected),
                  retry: () => controller.load(controller.selected),
                ),
                const SizedBox(height: 24),
                Text(
                  context.strings.defaultRegions,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final region in Region.defaults) ...[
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
