/// Defaults and the matching search entries use one favorite identity.
String favoriteRegionId(String id) =>
    const {
      'geonames-1835847': 'seoul',
      'geonames-1838519': 'busan',
      'geonames-1846265': 'jeju',
    }[id] ??
    id;

/// Only region identifiers are synchronized. Air/weather values remain API data.
class FavoritesSnapshot {
  FavoritesSnapshot({
    required this.regionIds,
    required this.ownerUid,
    required this.memberUids,
    this.fromCache = false,
  });
  final List<String> regionIds;
  final String ownerUid;
  final List<String> memberUids;
  final bool fromCache;

  static const maximum = 20;

  static List<String> changed(List<String> previous, String id, bool add) {
    id = favoriteRegionId(id);
    final next = previous.toSet();
    if (add) {
      if (!next.contains(id) && next.length >= maximum) {
        throw const FavoritesFailure(FavoritesFailureKind.limit);
      }
      next.add(id);
    } else {
      next.remove(id);
    }
    return List.unmodifiable(next);
  }
}

class FavoritesSession {
  const FavoritesSession(this.uid, this.groupId, this.ownedGroupId);
  final String uid;
  final String groupId;
  final String ownedGroupId;
  bool get isOwnList => groupId == ownedGroupId;
}

class SyncInvite {
  const SyncInvite(this.code, this.expiresAt);
  final String code;
  final DateTime expiresAt;
}

enum FavoritesFailureKind {
  configuration,
  network,
  permission,
  limit,
  invalidCode,
  expiredCode,
  usedCode,
  uncertain,
  invalidData,
  service,
}

class FavoritesFailure implements Exception {
  const FavoritesFailure(this.kind);
  final FavoritesFailureKind kind;
}

abstract interface class FavoritesRepository {
  Future<FavoritesSession> initialize();
  Stream<FavoritesSnapshot> watch(FavoritesSession session);
  Future<void> change(FavoritesSession session, String regionId, bool add);
  Future<SyncInvite> createInvite(FavoritesSession session);
  Future<SyncInvite?> readInvite(FavoritesSession session);
  Future<FavoritesSession> connect(FavoritesSession session, String code);
  Future<FavoritesSession> returnToOwnList(FavoritesSession session);
  Future<void> revoke(FavoritesSession session, String memberUid);
}
