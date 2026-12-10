import 'package:flutter/material.dart';

import '../domain/translation.dart';
import 'air_quality_widgets.dart';
import 'language_controller.dart';
import 'strings.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({this.firstRun = false, super.key});
  final bool firstRun;
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  AppLanguage? _selected;
  Future<void> _save() async {
    final controller = LanguageScope.of(context);
    final success = await controller.save(
      language: _selected ?? controller.language,
      step: widget.firstRun ? 1 : null,
    );
    if (success && mounted && !widget.firstRun) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final controller = LanguageScope.of(context);
    final selected = _selected ?? controller.language;
    return Scaffold(
      appBar: widget.firstRun
          ? null
          : AppBar(title: Text(context.strings.language)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              children: [
                const SizedBox(height: 24),
                const Center(
                  child: WhiteCard(
                    child: Icon(
                      Icons.wb_cloudy_outlined,
                      size: 38,
                      color: skyBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Sky State',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 30),
                Text(
                  context.strings.chooseLanguage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  context.strings.changeLanguageLater,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (controller.unsupportedPreference) ...[
                  Text(context.strings.unsupportedLanguage),
                  const SizedBox(height: 16),
                ],
                for (final language in [
                  AppLanguage.english,
                  AppLanguage.korean,
                  AppLanguage.chinese,
                ]) ...[
                  Semantics(
                    selected: selected == language,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selected == language
                              ? skyBlue
                              : Colors.transparent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: WhiteCard(
                        onTap: controller.busy
                            ? null
                            : () => setState(() => _selected = language),
                        child: Row(
                          children: [
                            const Icon(Icons.language, color: skyBlue),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    language.nativeName,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    language.description,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              selected == language
                                  ? Icons.check_circle_outline
                                  : Icons.circle_outlined,
                              color: selected == language
                                  ? skyBlue
                                  : const Color(0xFFBDC9D4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 32),
                if (controller.storageFailure)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(context.strings.preferencesFailed),
                  ),
                FilledButton.icon(
                  key: const Key('language-continue'),
                  onPressed: controller.busy ? null : _save,
                  label: Text(
                    widget.firstRun
                        ? context.strings.continueButton
                        : context.strings.saveLanguage,
                  ),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
