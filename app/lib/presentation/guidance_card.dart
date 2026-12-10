import 'package:flutter/material.dart';

import '../domain/translation.dart';
import 'air_quality_widgets.dart';
import 'language_controller.dart';
import 'model_screen.dart';
import 'strings.dart';
import 'translation_controller.dart';

class GuidanceCard extends StatefulWidget {
  const GuidanceCard({required this.source, super.key});
  final String source;
  @override
  State<GuidanceCard> createState() => _GuidanceCardState();
}

class _GuidanceCardState extends State<GuidanceCard> {
  TranslationResult? _result;
  String? _requestKey;
  int _generation = 0;
  bool _loading = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(GuidanceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  void _update({bool retry = false}) {
    final controller = TranslationScope.maybeOf(context);
    if (controller == null) return;
    final language = LanguageScope.of(context).language;
    final key = '${language.code}:${controller.revision}:${widget.source}';
    if (key == _requestKey && !retry) return;
    _requestKey = key;
    _result = null;
    _loading = true;
    final request = ++_generation;
    controller.translate(widget.source, language.code, bypassCache: retry).then(
      (value) {
        if (!mounted || request != _generation) return;
        setState(() {
          _result = value;
          _loading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (TranslationScope.maybeOf(context) == null) {
      return const SizedBox.shrink();
    }
    final result = _result;
    final needsModel = result?.origin == TranslationOrigin.missingModel;
    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.translate, color: skyBlue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.strings.guidance,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading) ...[
            Text(context.strings.translating),
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
          ],
          if (needsModel) Text(context.strings.translationMissing),
          if (result?.origin == TranslationOrigin.preparing)
            Text(context.strings.modelDownloading),
          if (result?.origin == TranslationOrigin.failure)
            Text(context.strings.translationFailed),
          if (result?.origin == TranslationOrigin.unsupported)
            Text(context.strings.translationUnsupported),
          const SizedBox(height: 8),
          SelectableText(
            result?.text ?? widget.source,
            key: const Key('conditions-guidance'),
          ),
          const SizedBox(height: 12),
          Text(
            context.strings.modelDataNotice,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (result?.translated == true) ...[
            const SizedBox(height: 12),
            Text(
              context.strings.automaticTranslation,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(context.strings.translationSource),
                    content: SingleChildScrollView(
                      child: SelectableText(widget.source),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.strings.confirm),
                      ),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    context.strings.viewOriginal,
                    style: const TextStyle(color: skyBlue),
                  ),
                ),
              ),
            ),
            // Unmodified official attribution graphic, displayed beside the result.
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/google_translate_attribution.png',
                width: 150,
                semanticLabel: 'powered by Google Translate',
              ),
            ),
          ],
          if (needsModel)
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const ModelScreen()),
              ),
              icon: const Icon(Icons.download_outlined),
              label: Text(context.strings.modelManagement),
            )
          else if (!_loading && result?.origin != TranslationOrigin.source)
            TextButton.icon(
              onPressed: () => setState(() => _update(retry: true)),
              icon: const Icon(Icons.translate),
              label: Text(context.strings.translateGoogle),
            ),
        ],
      ),
    );
  }
}
