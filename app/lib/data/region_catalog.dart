import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/region.dart';

class RegionCatalog {
  RegionCatalog(this.regions);
  final List<Region> regions;

  static Future<RegionCatalog> load() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/regions_kr.json'),
    ) as Map;
    return RegionCatalog(
      List.unmodifiable(
        (json['regions'] as List).map(
          (r) => Region(
            r['id'] as String,
            r['name'] as String,
            (r['latitude'] as num).toDouble(),
            (r['longitude'] as num).toDouble(),
            englishName: r['englishName'] as String,
            aliases: List<String>.from(r['aliases'] as List),
          ),
        ),
      ),
    );
  }

  Region? findId(String? id) {
    for (final r in [...Region.defaults, ...regions]) {
      if (r.id == id) return r;
    }
    return null;
  }

  static String normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[\s\-.,·]'), '');

  List<Region> search(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty || trimmed.runes.length > 50) return [];
    final query = normalize(trimmed);
    if (query.isEmpty) return [];
    final ranked = <(Region, int)>[];
    for (final r in regions) {
      var rank = 3;
      for (final name in [r.name, r.englishName, ...r.aliases]) {
        final n = normalize(name);
        final score = n == query
            ? 0
            : n.startsWith(query)
            ? 1
            : n.contains(query)
            ? 2
            : 3;
        if (score < rank) rank = score;
      }
      if (rank < 3) ranked.add((r, rank));
    }
    ranked.sort((a, b) {
      final order = a.$2.compareTo(b.$2);
      return order == 0 ? a.$1.name.compareTo(b.$1.name) : order;
    });
    return ranked.take(10).map((r) => r.$1).toList(growable: false);
  }
}
