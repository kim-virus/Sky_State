import 'strings.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/region.dart';
import 'air_quality_controller.dart';
import 'air_quality_widgets.dart';
import 'detail_screen.dart';
import 'favorites_controller.dart';
import 'favorites_widgets.dart';
import 'search_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({required this.air, super.key});
  final AirQualityController air;
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  FavoritesController? _favorites;
  final Set<String> _loaded = {};
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = FavoritesScope.of(context);
    if (_favorites != controller) {
      _favorites?.removeListener(_loadRegions);
      _favorites = controller;
      controller.addListener(_loadRegions);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (controller.session == null &&
          !controller.busy &&
          controller.failure == null) {
        unawaited(controller.initialize());
      }
      _loadRegions();
    });
  }

  Region? _region(String id) {
    final result = widget.air.catalog?.findId(id);
    if (result != null) return result;
    for (final r in Region.defaults) {
      if (r.id == id) return r;
    }
    return null;
  }

  void _loadRegions() {
    if (!mounted) return;
    for (final id in _favorites!.regionIds) {
      if (_loaded.add(id)) {
        final region = _region(id);
        if (region != null &&
            widget.air.stateOf(region).phase == RequestPhase.idle) {
          unawaited(widget.air.load(region));
        }
      }
    }
  }

  void _open(Region region) {
    widget.air.select(region);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(region: region, controller: widget.air),
      ),
    );
  }

  Future<void> _search() async {
    final region = await Navigator.of(context).push<Region>(
      MaterialPageRoute(
        builder: (_) => SearchScreen(catalog: widget.air.catalog),
      ),
    );
    if (region != null && mounted) _open(region);
  }

  @override
  void dispose() {
    _favorites?.removeListener(_loadRegions);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FavoritesScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.strings.favorites)),
      bottomSheet: c.failure == null
          ? null
          : const SafeArea(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: FavoritesStatus(),
              ),
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AnimatedBuilder(
              animation: widget.air,
              builder: (context, _) => ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  c.failure == null
                      ? 20
                      : MediaQuery.textScalerOf(context).scale(240),
                ),
                children: [
                  Text(
                    context.strings.savedCount(c.regionIds.length.toString()),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(context.strings.modelDataNotice),
                  const SizedBox(height: 16),
                  if (c.listening)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (c.snapshot != null && c.regionIds.isEmpty) ...[
                    const SizedBox(height: 16),
                    StatusPanel(
                      icon: Icons.favorite_border,
                      title: context.strings.favoritesEmpty,
                      message: context.strings.favoritesHelp,
                      primaryLabel: context.strings.search,
                      primary: _search,
                    ),
                  ],
                  for (final id in c.regionIds) ...[
                    const SizedBox(height: 16),
                    if (_region(id) case final region?)
                      RegionCard(
                        region: region,
                        state: widget.air.stateOf(region),
                        onSelect: () => _open(region),
                        retry: () => widget.air.load(region),
                        onDelete: c.busy ? null : () => c.change(id, false),
                      )
                    else
                      WhiteCard(child: Text(context.strings.unknownRegion)),
                  ],
                  if (c.regionIds.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _search,
                      icon: const Icon(Icons.add),
                      label: Text(context.strings.addRegion),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    context.strings.combinedSource,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  if (c.failure == null) const FavoritesStatus(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
