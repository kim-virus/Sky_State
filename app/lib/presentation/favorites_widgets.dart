import 'strings.dart';

import 'package:flutter/material.dart';

import '../domain/favorites.dart';
import 'air_quality_widgets.dart';
import 'favorites_controller.dart';

class FavoritesScope extends InheritedNotifier<FavoritesController> {
  const FavoritesScope({
    required FavoritesController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);
  static FavoritesController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FavoritesScope>()!.notifier!;
}

class FavoritesStatus extends StatelessWidget {
  const FavoritesStatus({super.key});
  @override
  Widget build(BuildContext context) {
    final c = FavoritesScope.of(context);
    if (c.busy) {
      return WhiteCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(
              c.slow
                  ? context.strings.cloudWaiting
                  : context.strings.cloudChecking,
            ),
          ],
        ),
      );
    }
    if (c.failure case final failure?) {
      return Material(
        color: const Color(0xFF26323F),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.strings.favoritesError(failure),
                style: const TextStyle(color: Colors.white),
                semanticsLabel:
                    '${context.strings.notice}. ${context.strings.favoritesError(failure)}',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF9CC9FF),
                  ),
                  onPressed: c.retry,
                  child: Text(
                    failure == FavoritesFailureKind.uncertain ||
                            failure == FavoritesFailureKind.permission
                        ? context.strings.checkConnection
                        : context.strings.retry,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (c.snapshot?.fromCache == true) {
      return WhiteCard(child: Text(context.strings.lastConfirmedList));
    }
    return const SizedBox.shrink();
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.regionId, {this.onManage, super.key});
  final String regionId;
  final VoidCallback? onManage;
  Future<void> _limit(BuildContext context) async {
    final manage = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.orange, size: 42),
        title: Text(context.strings.favoritesLimitTitle),
        content: Text(context.strings.favoritesLimitHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.strings.manageFavorites),
          ),
        ],
      ),
    );
    if (manage == true && context.mounted) onManage?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = FavoritesScope.of(context);
    final selected = c.contains(regionId);
    return IconButton.filledTonal(
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.redAccent,
      ),
      tooltip: selected
          ? context.strings.removeFavorite
          : context.strings.addFavorite,
      onPressed: c.busy
          ? null
          : () async {
              if (c.session == null) await c.initialize();
              if (!context.mounted || c.session == null) return;
              if (!selected &&
                  c.regionIds.length >= FavoritesSnapshot.maximum) {
                await _limit(context);
                return;
              }
              await c.change(regionId, !selected);
              if (!context.mounted) return;
              if (c.failure == FavoritesFailureKind.limit) {
                await _limit(context);
              } else if (c.failure != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.strings.favoritesError(c.failure!)),
                    action: SnackBarAction(
                      label: context.strings.retry,
                      onPressed: c.retry,
                    ),
                  ),
                );
              }
            },
      icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
    );
  }
}
