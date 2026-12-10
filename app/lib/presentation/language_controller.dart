import 'package:flutter/material.dart';

import '../domain/translation.dart';

class LanguageController extends ChangeNotifier {
  LanguageController(
    this.store, {
    AppPreferences initial = const AppPreferences(),
  }) : preferences = initial;
  final AppPreferencesStore store;
  AppPreferences preferences;
  bool busy = false;
  bool storageFailure = false;
  bool unsupportedPreference = false;
  AppLanguage get language => preferences.language;
  int get step => preferences.onboardingStep;
  Future<void> load() async {
    try {
      preferences = await store.read();
    } on FormatException {
      unsupportedPreference = true;
    } catch (_) {
      storageFailure = true;
    }
    notifyListeners();
  }

  Future<bool> save({AppLanguage? language, int? step}) async {
    if (busy) return false;
    busy = true;
    storageFailure = false;
    notifyListeners();
    final next = AppPreferences(
      language: language ?? this.language,
      onboardingStep: step ?? this.step,
    );
    try {
      await store.write(next);
      preferences = next;
      unsupportedPreference = false;
      return true;
    } catch (_) {
      storageFailure = true;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

class LanguageScope extends InheritedNotifier<LanguageController> {
  const LanguageScope({
    required LanguageController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);
  static LanguageController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()!.notifier!;
}
