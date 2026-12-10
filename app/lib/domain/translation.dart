enum AppLanguage {
  korean('ko', '한국어', 'Korean'),
  english('en', 'English', 'English'),
  chinese('zh', '简体中文', 'Chinese · Simplified');

  const AppLanguage(this.code, this.nativeName, this.description);
  final String code;
  final String nativeName;
  final String description;
  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}

enum ModelState { checking, absent, downloading, installed, deleting, failed }

enum TranslationOrigin {
  source,
  model,
  cache,
  preparing,
  missingModel,
  failure,
  unsupported,
}

class TranslationResult {
  const TranslationResult(
    this.text,
    this.origin, {
    this.elapsed = Duration.zero,
  });
  final String text;
  final TranslationOrigin origin;
  final Duration elapsed;
  bool get translated =>
      origin == TranslationOrigin.model || origin == TranslationOrigin.cache;
}

abstract interface class TranslationEngine {
  Future<bool> isInstalled(AppLanguage language);
  Future<void> download(AppLanguage language);
  Future<void> delete(AppLanguage language);
  Future<String> translate(String source, AppLanguage target);
  Future<void> close();
}

abstract interface class TranslationCache {
  Future<String?> read(String key);
  Future<void> write(String key, String value, AppLanguage target);
  Future<void> removeLanguage(AppLanguage target);
}

class AppPreferences {
  const AppPreferences({
    this.language = AppLanguage.korean,
    this.onboardingStep = 0,
  });
  final AppLanguage language;

  /// 0 = language, 1 = anonymous sync setup, 2 = home.
  final int onboardingStep;
}

abstract interface class AppPreferencesStore {
  Future<AppPreferences> read();
  Future<void> write(AppPreferences preferences);
}
