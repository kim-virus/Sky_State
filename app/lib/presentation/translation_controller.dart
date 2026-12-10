import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

import '../domain/translation.dart';

class TranslationController extends ChangeNotifier {
  TranslationController(this.engine, this.cache);
  final TranslationEngine engine;
  final TranslationCache cache;
  final states = {for (final l in AppLanguage.values) l: ModelState.checking};
  final failures = <AppLanguage>{};
  final _mutating = <AppLanguage>{};
  Future<void> _tail = Future.value();
  bool _disposed = false;
  int revision = 0;
  static const catalogRevision = 'guidance-v3';
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Keep native translation, model mutations and cache writes in one queue.
  /// A failed job must never poison subsequent jobs.
  Future<T> _serial<T>(Future<T> Function() task) {
    final result = _tail.then((_) => task());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<void> refresh() => _serial(() async {
    for (final l in AppLanguage.values) {
      if (_mutating.contains(l)) continue;
      try {
        states[l] = await engine.isInstalled(l)
            ? ModelState.installed
            : ModelState.absent;
      } catch (_) {
        states[l] = ModelState.failed;
        failures.add(l);
      }
    }
    _notify();
  });
  bool get busy => _mutating.isNotEmpty;

  Future<void> download(AppLanguage language) async {
    if (_mutating.contains(language) || language == AppLanguage.english) return;
    _mutating.add(language);
    failures.remove(language);
    states[language] = ModelState.downloading;
    _notify();
    await _serial(() async {
      try {
        await engine.download(language);
        states[language] = await engine.isInstalled(language)
            ? ModelState.installed
            : ModelState.failed;
        if (states[language] != ModelState.installed) failures.add(language);
      } catch (_) {
        // ML Kit manages temporary downloads. Remove an unsuccessful model via
        // its API, never by touching the device filesystem ourselves.
        try {
          await engine.delete(language);
        } catch (_) {
          /* Rechecked on retry. */
        }
        states[language] = ModelState.failed;
        failures.add(language);
      } finally {
        _mutating.remove(language);
        revision++;
        _notify();
      }
    });
  }

  Future<void> delete(AppLanguage language) async {
    if (_mutating.contains(language) || language == AppLanguage.english) return;
    _mutating.add(language);
    failures.remove(language);
    states[language] = ModelState.deleting;
    _notify();
    await _serial(() async {
      try {
        await engine.delete(language);
        await cache.removeLanguage(language);
        states[language] = ModelState.absent;
      } catch (_) {
        states[language] = ModelState.failed;
        failures.add(language);
      } finally {
        _mutating.remove(language);
        revision++;
        _notify();
      }
    });
  }

  Future<TranslationResult> translate(
    String source,
    String targetCode, {
    bool bypassCache = false,
  }) {
    final target = AppLanguage.fromCode(targetCode);
    if (target == null) {
      return Future.value(
        TranslationResult(source, TranslationOrigin.unsupported),
      );
    }
    if (target == AppLanguage.english) {
      return Future.value(TranslationResult(source, TranslationOrigin.source));
    }
    // Never leave a screen waiting behind a Wi-Fi/model operation. The model
    // revision triggers a fresh translation after the operation completes.
    if (busy) {
      return Future.value(
        TranslationResult(source, TranslationOrigin.preparing),
      );
    }
    return _serial(() async {
      final timer = Stopwatch()..start();
      TranslationResult result(String text, TranslationOrigin origin) =>
          TranslationResult(text, origin, elapsed: timer.elapsed);
      final language = AppLanguage.fromCode(targetCode);
      if (language == null) {
        return result(source, TranslationOrigin.unsupported);
      }
      if (language == AppLanguage.english) {
        return result(source, TranslationOrigin.source);
      }
      final key =
          'en:${language.code}:$catalogRevision:${sha256.convert(utf8.encode(source))}';
      // Cached copy remains usable offline, but deletion explicitly removes it.
      if (!bypassCache) {
        try {
          final saved = await cache.read(key);
          if (saved != null && saved.trim().isNotEmpty) {
            return result(saved, TranslationOrigin.cache);
          }
        } catch (_) {
          /* Cache failure does not prevent native translation. */
        }
      }
      try {
        if (!await engine.isInstalled(language)) {
          return result(source, TranslationOrigin.missingModel);
        }
        final text = await engine.translate(source, language);
        if (text.trim().isEmpty) {
          return result(source, TranslationOrigin.failure);
        }
        try {
          await cache.write(key, text, language);
        } catch (_) {
          /* Keep successful result. */
        }
        return result(text, TranslationOrigin.model);
      } catch (_) {
        return result(source, TranslationOrigin.failure);
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_tail.then((_) => engine.close()).catchError((Object _) {}));
    super.dispose();
  }
}

class TranslationScope extends InheritedNotifier<TranslationController> {
  const TranslationScope({
    required TranslationController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);
  static TranslationController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TranslationScope>()?.notifier;
}
