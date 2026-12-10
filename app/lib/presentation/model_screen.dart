import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/translation.dart';
import 'air_quality_widgets.dart';
import 'translation_controller.dart';
import 'strings.dart';

class ModelScreen extends StatefulWidget {
  const ModelScreen({super.key});
  @override
  State<ModelScreen> createState() => _ModelScreenState();
}

class _ModelScreenState extends State<ModelScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(TranslationScope.maybeOf(context)?.refresh());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(TranslationScope.maybeOf(context)?.refresh());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _delete(
    TranslationController controller,
    AppLanguage language,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.strings.deleteModelTitle),
        content: Text(context.strings.deleteModelHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.strings.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.delete(language);
  }

  @override
  Widget build(BuildContext context) {
    final controller = TranslationScope.maybeOf(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(context.strings.modelManagement)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(context.strings.modelHelp),
                const SizedBox(height: 20),
                for (final language in AppLanguage.values) ...[
                  WhiteCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          language.nativeName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (language == AppLanguage.english)
                          Text(context.strings.englishSource)
                        else ...[
                          Text(
                            context.strings.modelSize,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(switch (controller.states[language]!) {
                            ModelState.checking =>
                              context.strings.modelChecking,
                            ModelState.absent => context.strings.modelAbsent,
                            ModelState.downloading =>
                              context.strings.modelDownloading,
                            ModelState.installed =>
                              context.strings.modelInstalled,
                            ModelState.deleting =>
                              context.strings.modelDeleting,
                            ModelState.failed => context.strings.modelFailed,
                          }),
                          if (controller.states[language] ==
                                  ModelState.downloading ||
                              controller.states[language] ==
                                  ModelState.deleting) ...[
                            const SizedBox(height: 16),
                            const LinearProgressIndicator(),
                            const SizedBox(height: 12),
                            Text(context.strings.modelProgressHelp),
                          ] else ...[
                            if (controller.failures.contains(language)) ...[
                              const SizedBox(height: 8),
                              Text(context.strings.modelFailureHelp),
                            ],
                            const SizedBox(height: 12),
                            if (controller.states[language] ==
                                ModelState.installed)
                              OutlinedButton.icon(
                                key: Key('delete-model-${language.code}'),
                                onPressed: controller.busy
                                    ? null
                                    : () => _delete(controller, language),
                                icon: const Icon(Icons.delete_outline),
                                label: Text(context.strings.delete),
                              )
                            else
                              FilledButton.icon(
                                key: Key('download-model-${language.code}'),
                                onPressed: controller.busy
                                    ? null
                                    : () => controller.download(language),
                                icon: const Icon(Icons.download_outlined),
                                label: Text(
                                  controller.failures.contains(language)
                                      ? context.strings.retry
                                      : context.strings.download,
                                ),
                              ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextButton.icon(
                  onPressed: controller.busy ? null : controller.refresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.strings.refreshModels),
                ),
                const SizedBox(height: 16),
                Text(context.strings.translationPrivacy),
                const SizedBox(height: 12),
                Text(
                  context.strings.translationDisclaimer,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const CreditLink(
                  'Google Translate',
                  'https://translate.google.com/',
                ),
                const CreditLink(
                  'Google ML Kit',
                  'https://developers.google.com/ml-kit/language/translation',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
