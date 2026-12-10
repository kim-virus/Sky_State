import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_state/config/firebase_connection.dart';

void main() {
  // Deliberately fictitious settings; no external service is contacted.
  const android = {
    'FIREBASE_API_KEY': 'test-android-client',
    'FIREBASE_APP_ID': '1:123:android:test',
    'FIREBASE_PROJECT_ID': 'test-project',
    'FIREBASE_MESSAGING_SENDER_ID': '123',
  };
  const both = {
    ...android,
    'FIREBASE_IOS_API_KEY': 'test-ios-client',
    'FIREBASE_IOS_APP_ID': '1:123:ios:test',
    'FIREBASE_IOS_BUNDLE_ID': FirebaseConnection.iosBundleIdentifier,
  };

  test('existing Android settings remain sufficient', () {
    final config = FirebaseConnection.fromValues(
      android,
      platform: TargetPlatform.android,
    )!;
    expect(config.options.appId, android['FIREBASE_APP_ID']);
    expect(config.options.iosBundleId, isNull);
  });

  test('iOS requires its own registration and never falls back to Android', () {
    expect(
      FirebaseConnection.fromValues(android, platform: TargetPlatform.iOS),
      isNull,
    );
    final config = FirebaseConnection.fromValues(
      both,
      platform: TargetPlatform.iOS,
    )!;
    expect(config.options.apiKey, both['FIREBASE_IOS_API_KEY']);
    expect(config.options.appId, both['FIREBASE_IOS_APP_ID']);
    expect(config.options.projectId, android['FIREBASE_PROJECT_ID']);
    expect(config.options.iosBundleId, FirebaseConnection.iosBundleIdentifier);
  });

  test(
    'wrong platform, project number, bundle and placeholders fail safely',
    () {
      for (final change in [
        {'FIREBASE_IOS_APP_ID': '1:123:android:test'},
        {'FIREBASE_IOS_APP_ID': '1:999:ios:test'},
        {'FIREBASE_IOS_BUNDLE_ID': 'test.other.app'},
        {'FIREBASE_IOS_API_KEY': 'REPLACE_WITH_CLIENT_KEY'},
        {'FIREBASE_PROJECT_ID': ''},
      ]) {
        expect(
          FirebaseConnection.fromValues({
            ...both,
            ...change,
          }, platform: TargetPlatform.iOS),
          isNull,
        );
      }
      expect(
        FirebaseConnection.fromValues(both, platform: TargetPlatform.windows),
        isNull,
      );
    },
  );
}
