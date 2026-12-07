import 'package:firebase_core/firebase_core.dart';

/// Firebase client identifiers are supplied locally, never source defaults.
class FirebaseConnection {
  const FirebaseConnection(
    this.apiKey,
    this.appId,
    this.projectId,
    this.senderId,
  );
  final String apiKey;
  final String appId;
  final String projectId;
  final String senderId;

  static FirebaseConnection? fromEnvironment() {
    const config = FirebaseConnection(
      String.fromEnvironment('FIREBASE_API_KEY'),
      String.fromEnvironment('FIREBASE_APP_ID'),
      String.fromEnvironment('FIREBASE_PROJECT_ID'),
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    );
    if ([
      config.apiKey,
      config.appId,
      config.projectId,
      config.senderId,
    ].any((v) => v.isEmpty || v.contains('REPLACE'))) {
      return null;
    }
    return config;
  }

  FirebaseOptions get options => FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    projectId: projectId,
    messagingSenderId: senderId,
  );
}
