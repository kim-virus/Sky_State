import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/favorites.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController(this.repository);
  final FavoritesRepository? repository;
  FavoritesSession? session;
  FavoritesSnapshot? snapshot;
  SyncInvite? invite;
  FavoritesFailureKind? failure;
  bool busy = false;
  bool slow = false;
  bool listening = false;
  bool _disposed = false;
  int _generation = 0;
  StreamSubscription<FavoritesSnapshot>? _subscription;
  Timer? _slowTimer;
  Future<void> Function()? _lastOperation;

  List<String> get regionIds => snapshot?.regionIds ?? [];
  bool get isOwner => session != null && snapshot?.ownerUid == session!.uid;
  bool contains(String id) => regionIds.contains(favoriteRegionId(id));

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _run(Future<void> Function() task) async {
    if (_disposed || busy) return;
    busy = true;
    slow = false;
    failure = null;
    _lastOperation = task;
    _slowTimer = Timer(const Duration(seconds: 10), () {
      slow = true;
      _notify();
    });
    _notify();
    try {
      await task();
    } on FavoritesFailure catch (e) {
      failure = e.kind;
    } catch (_) {
      failure = FavoritesFailureKind.service;
    } finally {
      _slowTimer?.cancel();
      busy = false;
      slow = false;
      _notify();
    }
  }

  Future<void> initialize() => _run(() async {
    if (repository == null) {
      throw const FavoritesFailure(FavoritesFailureKind.configuration);
    }
    await _listen(await repository!.initialize());
  });

  Future<void> _listen(FavoritesSession next) async {
    final generation = ++_generation;
    // Retiring a quiet stream can wait for its upstream cleanup. The new
    // membership is already committed; never delay switching the visible list.
    // The generation check rejects every callback from the retired listener.
    final previous = _subscription;
    _subscription = null;
    if (previous != null) {
      unawaited(previous.cancel().catchError((Object _) {}));
    }
    if (_disposed) return;
    session = next;
    snapshot = null;
    invite = null;
    listening = true;
    _notify();
    _subscription = repository!
        .watch(next)
        .listen(
          (value) {
            if (_disposed || generation != _generation) return;
            snapshot = value;
            listening = false;
            _notify();
          },
          onError: (Object error) {
            if (_disposed || generation != _generation) return;
            failure = error is FavoritesFailure
                ? error.kind
                : FavoritesFailureKind.service;
            // Never keep displaying protected data after confirmed access denial.
            if (failure == FavoritesFailureKind.permission) {
              snapshot = null;
              invite = null;
            }
            listening = false;
            _notify();
          },
        );
  }

  Future<void> change(String id, bool add) => _run(() async {
    final current = session;
    if (current == null || repository == null) {
      throw const FavoritesFailure(FavoritesFailureKind.configuration);
    }
    // The server enforces the limit too. Never optimistically change the list.
    await repository!.change(current, id, add);
  });

  Future<void> retry() {
    // Re-read authoritative membership after an ambiguous result/access error.
    if (failure == FavoritesFailureKind.uncertain ||
        failure == FavoritesFailureKind.permission ||
        _lastOperation == null) {
      return initialize();
    }
    return _run(_lastOperation!);
  }

  Future<void> createInvite() => _run(() async {
    if (session == null || repository == null) {
      throw const FavoritesFailure(FavoritesFailureKind.configuration);
    }
    invite = await repository!.createInvite(session!);
  });

  Future<void> readInvite() => _run(() async {
    if (session != null && repository != null) {
      invite = await repository!.readInvite(session!);
    }
  });

  Future<void> connect(String code) => _run(() async {
    if (session == null || repository == null) {
      throw const FavoritesFailure(FavoritesFailureKind.configuration);
    }
    final normalized = code.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(normalized)) {
      throw const FavoritesFailure(FavoritesFailureKind.invalidCode);
    }
    await _listen(await repository!.connect(session!, normalized));
  });

  Future<void> returnToOwnList() => _run(() async {
    if (session != null && repository != null) {
      await _listen(await repository!.returnToOwnList(session!));
    }
  });

  Future<void> revoke(String uid) => _run(() async {
    if (session != null && repository != null) {
      await repository!.revoke(session!, uid);
    }
  });

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _slowTimer?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
