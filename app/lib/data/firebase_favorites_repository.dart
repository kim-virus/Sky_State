import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../config/firebase_connection.dart';
import '../domain/favorites.dart';
import 'region_catalog.dart';

class FirebaseFavoritesRepository implements FavoritesRepository {
  FirebaseFavoritesRepository(this.config, this.catalog);
  final FirebaseConnection config;
  final RegionCatalog catalog;
  FirebaseAuth? _auth;
  FirebaseFirestore? _database;
  FirebaseFirestore get db => _database!;
  final Random _random = Random.secure();

  Future<void> _ready() async {
    if (_database != null) return;
    final app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp(options: config.options)
        : Firebase.app();
    _auth = FirebaseAuth.instanceFor(app: app);
    _database = FirebaseFirestore.instanceFor(app: app);
    // Keep the last confirmed list in memory, not a disk cache of revoked data.
    db.settings = const Settings(persistenceEnabled: false);
  }

  DocumentReference<Map<String, dynamic>> profile(String uid) =>
      db.collection('profiles').doc(uid);
  DocumentReference<Map<String, dynamic>> group(String id) =>
      db.collection('favoriteGroups').doc(id);
  DocumentReference<Map<String, dynamic>> invitation(String code) =>
      db.collection('syncInvites').doc(code);

  static FavoritesFailure failure(Object error) {
    if (error is FavoritesFailure) return error;
    if (error is TimeoutException) {
      return const FavoritesFailure(FavoritesFailureKind.network);
    }
    if (error is FirebaseException) {
      return FavoritesFailure(switch (error.code) {
        'permission-denied' ||
        'unauthenticated' => FavoritesFailureKind.permission,
        'unavailable' ||
        'network-request-failed' => FavoritesFailureKind.network,
        'deadline-exceeded' || 'unknown' => FavoritesFailureKind.uncertain,
        'invalid-api-key' ||
        'app-not-authorized' ||
        'operation-not-allowed' => FavoritesFailureKind.configuration,
        _ => FavoritesFailureKind.service,
      });
    }
    return const FavoritesFailure(FavoritesFailureKind.invalidData);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw failure(error);
    }
  }

  Future<T> _transaction<T>(TransactionHandler<T> action) => db.runTransaction(
    action,
    timeout: const Duration(seconds: 15),
    maxAttempts: 3,
  );

  @override
  Future<FavoritesSession> initialize() => _guard(() async {
    await _ready();
    final user = _auth!.currentUser ?? (await _auth!.signInAnonymously()).user;
    if (user == null || !user.isAnonymous) {
      throw const FavoritesFailure(FavoritesFailureKind.permission);
    }
    final owned = db.collection('favoriteGroups').doc();
    return _transaction((tx) async {
      final existing = await tx.get(profile(user.uid));
      if (existing.exists) {
        final data = existing.data()!;
        return FavoritesSession(
          user.uid,
          data['groupId'] as String,
          data['ownedGroupId'] as String,
        );
      }
      tx.set(owned, {
        'ownerUid': user.uid,
        'members': {user.uid: true},
        'regionIds': <String>[],
        'activeCode': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(profile(user.uid), {
        'groupId': owned.id,
        'ownedGroupId': owned.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return FavoritesSession(user.uid, owned.id, owned.id);
    });
  });

  @override
  Stream<FavoritesSnapshot> watch(FavoritesSession session) async* {
    try {
      await for (final document in group(
        session.groupId,
      ).snapshots(includeMetadataChanges: true)) {
        // A local pending write must never be presented as a confirmed save.
        if (document.metadata.hasPendingWrites) continue;
        final data = document.data();
        if (data == null) {
          if (document.metadata.isFromCache) continue;
          throw const FavoritesFailure(FavoritesFailureKind.permission);
        }
        final members = Map<String, dynamic>.from(data['members'] as Map);
        if (members[session.uid] != true) {
          throw const FavoritesFailure(FavoritesFailureKind.permission);
        }
        final ids = List<String>.from(data['regionIds'] as List);
        if (ids.length > FavoritesSnapshot.maximum ||
            ids.toSet().length != ids.length) {
          throw const FavoritesFailure(FavoritesFailureKind.invalidData);
        }
        yield FavoritesSnapshot(
          regionIds: List.unmodifiable(ids),
          ownerUid: data['ownerUid'] as String,
          memberUids: List.unmodifiable(members.keys),
          fromCache: document.metadata.isFromCache,
        );
      }
    } catch (error) {
      throw failure(error);
    }
  }

  @override
  Future<void> change(FavoritesSession session, String regionId, bool add) =>
      _guard(() async {
        if (add && catalog.findId(regionId) == null) {
          throw const FavoritesFailure(FavoritesFailureKind.invalidData);
        }
        await _transaction((tx) async {
          final document = await tx.get(group(session.groupId));
          final data = document.data();
          if (data == null) {
            throw const FavoritesFailure(FavoritesFailureKind.permission);
          }
          final ids = FavoritesSnapshot.changed(
            List<String>.from(data['regionIds'] as List),
            regionId,
            add,
          );
          tx.update(document.reference, {
            'regionIds': ids,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        });
      });

  String _code() {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(
      6,
      (_) => alphabet[_random.nextInt(alphabet.length)],
    ).join();
  }

  @override
  Future<SyncInvite> createInvite(FavoritesSession session) => _guard(() async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = _code();
      final created = await _transaction<bool>((tx) async {
        final doc = await tx.get(group(session.groupId));
        final candidate = await tx.get(invitation(code));
        final data = doc.data()!;
        if (data['ownerUid'] != session.uid) {
          throw const FavoritesFailure(FavoritesFailureKind.permission);
        }
        if (candidate.exists) return false;
        final oldCode = data['activeCode'] as String;
        if (oldCode.isNotEmpty) tx.delete(invitation(oldCode));
        tx.set(invitation(code), {
          'groupId': session.groupId,
          'ownerUid': session.uid,
          'createdAt': FieldValue.serverTimestamp(),
          'claimedBy': '',
        });
        tx.update(doc.reference, {
          'activeCode': code,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return true;
      });
      if (created) {
        // The server timestamp, not the device clock, starts the ten-minute TTL.
        final doc = await invitation(code)
            .get(const GetOptions(source: Source.server));
        return SyncInvite(
          code,
          (doc.data()!['createdAt'] as Timestamp).toDate().add(
            const Duration(minutes: 10),
          ),
        );
      }
    }
    throw const FavoritesFailure(FavoritesFailureKind.service);
  });

  @override
  Future<SyncInvite?> readInvite(FavoritesSession session) => _guard(() async {
    final doc = await group(session.groupId)
        .get(const GetOptions(source: Source.server));
    final data = doc.data()!;
    if (data['ownerUid'] != session.uid) return null;
    final code = data['activeCode'] as String;
    if (code.isEmpty) return null;
    final invite = await invitation(code)
        .get(const GetOptions(source: Source.server));
    final value = invite.data();
    if (value == null || value['claimedBy'] != '') return null;
    return SyncInvite(
      code,
      (value['createdAt'] as Timestamp).toDate().add(
        const Duration(minutes: 10),
      ),
    );
  });

  @override
  Future<FavoritesSession> connect(
    FavoritesSession session,
    String code,
  ) => _guard(
    () => _transaction((tx) async {
      if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(code)) {
        throw const FavoritesFailure(FavoritesFailureKind.invalidCode);
      }
      final invite = await tx.get(invitation(code));
      final data = invite.data();
      if (data == null) {
        throw const FavoritesFailure(FavoritesFailureKind.invalidCode);
      }
      if (data['claimedBy'] != '') {
        throw const FavoritesFailure(FavoritesFailureKind.usedCode);
      }
      final target = data['groupId'] as String;
      if (target == session.groupId) {
        throw const FavoritesFailure(FavoritesFailureKind.invalidCode);
      }
      // No reading of a foreign favorites list before membership is granted.
      // Rules verify expiry using request.time and consume this code atomically.
      tx.update(invite.reference, {'claimedBy': session.uid});
      tx.update(group(target), {
        FieldPath(['members', session.uid]): true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.update(profile(session.uid), {
        'groupId': target,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return FavoritesSession(session.uid, target, session.ownedGroupId);
    }),
  );

  @override
  Future<FavoritesSession> returnToOwnList(FavoritesSession session) => _guard(
    () => _transaction((tx) async {
      await tx.get(group(session.ownedGroupId));
      tx.update(profile(session.uid), {
        'groupId': session.ownedGroupId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return FavoritesSession(
        session.uid,
        session.ownedGroupId,
        session.ownedGroupId,
      );
    }),
  );

  @override
  Future<void> revoke(FavoritesSession session, String memberUid) =>
      _guard(() async {
        await _transaction((tx) async {
          final doc = await tx.get(group(session.groupId));
          final data = doc.data()!;
          if (data['ownerUid'] != session.uid || memberUid == session.uid) {
            throw const FavoritesFailure(FavoritesFailureKind.permission);
          }
          tx.update(doc.reference, {
            FieldPath(['members', memberUid]): FieldValue.delete(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        });
      });
}
