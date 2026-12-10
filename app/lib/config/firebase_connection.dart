import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase client identifiers are supplied locally, never source defaults.
class FirebaseConnection {
  const FirebaseConnection(
    this.apiKey,
    this.appId,
    this.projectId,
    this.senderId, {
    this.iosBundleId,
  });
  final String apiKey;
  final String appId;
  final String projectId;
  final String senderId;
  final String? iosBundleId;

  // Must match the iOS Runner target; this is an app identifier, not a key.
  static const iosBundleIdentifier = 'kr.skystate.skyState';

  static FirebaseConnection? fromEnvironment() {
    if (kIsWeb) return null;
    return fromValues(const {
      'FIREBASE_API_KEY': String.fromEnvironment('FIREBASE_API_KEY'),
      'FIREBASE_APP_ID': String.fromEnvironment('FIREBASE_APP_ID'),
      'FIREBASE_PROJECT_ID': String.fromEnvironment('FIREBASE_PROJECT_ID'),
      'FIREBASE_MESSAGING_SENDER_ID': String.fromEnvironment(
        'FIREBASE_MESSAGING_SENDER_ID',
      ),
      'FIREBASE_IOS_API_KEY': String.fromEnvironment('FIREBASE_IOS_API_KEY'),
      'FIREBASE_IOS_APP_ID': String.fromEnvironment('FIREBASE_IOS_APP_ID'),
      'FIREBASE_IOS_BUNDLE_ID': String.fromEnvironment(
        'FIREBASE_IOS_BUNDLE_ID',
      ),
    }, platform: defaultTargetPlatform);
  }

  /// Never initialize an Apple app with the Android Firebase registration.
  static FirebaseConnection? fromValues(
    Map<String, String> values, {
    required TargetPlatform platform,
  }) {
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) {
      return null;
    }
    final isIos = platform == TargetPlatform.iOS;
    final config = FirebaseConnection(
      values[isIos ? 'FIREBASE_IOS_API_KEY' : 'FIREBASE_API_KEY'] ?? '',
      values[isIos ? 'FIREBASE_IOS_APP_ID' : 'FIREBASE_APP_ID'] ?? '',
      values['FIREBASE_PROJECT_ID'] ?? '',
      values['FIREBASE_MESSAGING_SENDER_ID'] ?? '',
      iosBundleId: isIos ? values['FIREBASE_IOS_BUNDLE_ID'] : null,
    );
    if ([
      config.apiKey,
      config.appId,
      config.projectId,
      config.senderId,
    ].any((v) => v.isEmpty || v.contains('REPLACE'))) {
      return null;
    }
    final parts = config.appId.split(':');
    if (parts.length != 4 ||
        parts[0] != '1' ||
        parts[1] != config.senderId ||
        parts[2] != (isIos ? 'ios' : 'android') ||
        parts[3].isEmpty ||
        (isIos && config.iosBundleId != iosBundleIdentifier)) {
      return null;
    }
    return config;
  }

  FirebaseOptions get options => FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    projectId: projectId,
    messagingSenderId: senderId,
    iosBundleId: iosBundleId,
  );
}
