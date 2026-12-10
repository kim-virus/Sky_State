import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/region_catalog.dart';
import '../domain/region.dart';
import 'air_quality_widgets.dart';
import 'strings.dart';
import 'navigation.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({required this.catalog, super.key});
  final RegionCatalog? catalog;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _submitted = false;
  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void clear() {
    _input.clear();
    setState(() => _submitted = false);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final query = _input.text.trim();
    final results = widget.catalog?.search(query) ?? <Region>[];
    return Scaffold(
      bottomNavigationBar: AppNavigationScope.of(context) == null
          ? null
          : const AppNavigationBar(closeRoute: true),
      appBar: AppBar(
        toolbarHeight: 92,
        title: TextField(
          key: const ValueKey('region-search'),
          controller: _input,
          focusNode: _focus,
          autofocus: true,
          maxLength: 50,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() => _submitted = false),
          onSubmitted: (_) {
            setState(() => _submitted = true);
            _focus.unfocus();
          },
          decoration: InputDecoration(
            labelText: context.strings.search,
            counterText: '',
            isDense: true,
            hintText: context.strings.searchHint,
            filled: true,
            fillColor: Colors.white,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              onPressed: clear,
              tooltip: context.strings.clearSearch,
              icon: const Icon(Icons.close),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            errorText: _submitted && query.isEmpty
                ? context.strings.searchLength
                : null,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(context.strings.searchHelp),
                const SizedBox(height: 4),
                Text(
                  context.strings.searchScope,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                if (widget.catalog == null)
                  WhiteCard(child: Text(context.strings.catalogError))
                else if (query.isEmpty)
                  WhiteCard(child: Text(context.strings.searchHint))
                else if (results.isEmpty)
                  StatusPanel(
                    icon: Icons.search_off,
                    title: context.strings.noSearchResults,
                    message: context.strings.noSearchHelp,
                    primaryLabel: context.strings.clearSearch,
                    primary: clear,
                  )
                else ...[
                  Text(
                    '${context.strings.searchResults} · ${results.length}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  for (final region in results) ...[
                    WhiteCard(
                      onTap: () => Navigator.pop(context, region),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.regionName(region),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  region.englishName,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: skyBlue),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(context.strings.resultsLimit),
                ],
                const SizedBox(height: 24),
                Text(
                  context.strings.searchSource,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const CreditLink('GeoNames', 'https://www.geonames.org/'),
                const CreditLink(
                  'CC BY 4.0',
                  'https://creativecommons.org/licenses/by/4.0/',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
