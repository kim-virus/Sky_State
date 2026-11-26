import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/region_catalog.dart';
import '../domain/region.dart';
import 'air_quality_widgets.dart';
import 'strings.dart';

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
      appBar: AppBar(title: const Text(Strings.search)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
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
                    labelText: Strings.search,
                    hintText: Strings.searchHint,
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: clear,
                      tooltip: Strings.clearSearch,
                      icon: const Icon(Icons.close),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    errorText: _submitted && query.isEmpty
                        ? Strings.searchLength
                        : null,
                  ),
                ),
                const Text(Strings.searchHelp),
                const SizedBox(height: 4),
                Text(
                  Strings.searchScope,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                if (widget.catalog == null)
                  const WhiteCard(child: Text(Strings.catalogError))
                else if (query.isEmpty)
                  const WhiteCard(child: Text(Strings.searchHint))
                else if (results.isEmpty)
                  StatusPanel(
                    icon: Icons.search_off,
                    title: Strings.noSearchResults,
                    message: Strings.noSearchHelp,
                    primaryLabel: Strings.clearSearch,
                    primary: clear,
                  )
                else ...[
                  Text(
                    '${Strings.searchResults} · ${results.length}',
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
                                  region.name,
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
                  const Text(Strings.resultsLimit),
                ],
                const SizedBox(height: 24),
                Text(
                  Strings.searchSource,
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
