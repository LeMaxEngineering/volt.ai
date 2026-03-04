import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

const String _firebaseProjectId = String.fromEnvironment(
  'FIREBASE_PROJECT_ID',
  defaultValue: 'voltai-e42e7',
);
const String _firebaseStorageBucket = String.fromEnvironment(
  'FIREBASE_STORAGE_BUCKET',
  defaultValue: 'voltai-e42e7.firebasestorage.app',
);
const String _firebaseAuthDomain = String.fromEnvironment(
  'FIREBASE_AUTH_DOMAIN',
  defaultValue: 'voltai-e42e7.firebaseapp.com',
);
const String _firebaseMessagingSenderId = String.fromEnvironment(
  'FIREBASE_MESSAGING_SENDER_ID',
  defaultValue: '771674839318',
);
const String _firebaseMeasurementId = String.fromEnvironment(
  'FIREBASE_MEASUREMENT_ID',
  defaultValue: 'G-TVQTQ7N55W',
);

const String _firebaseAndroidApiKey = String.fromEnvironment(
  'FIREBASE_ANDROID_API_KEY',
);
const String _firebaseAndroidAppId = String.fromEnvironment(
  'FIREBASE_ANDROID_APP_ID',
);

const String _firebaseIosApiKey = String.fromEnvironment(
  'FIREBASE_IOS_API_KEY',
);
const String _firebaseIosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
const String _firebaseIosBundleId = String.fromEnvironment(
  'FIREBASE_IOS_BUNDLE_ID',
  defaultValue: 'com.lemax.voltai',
);

const String _firebaseMacosApiKey = String.fromEnvironment(
  'FIREBASE_MACOS_API_KEY',
);
const String _firebaseMacosAppId = String.fromEnvironment(
  'FIREBASE_MACOS_APP_ID',
);

const String _firebaseWebApiKey = String.fromEnvironment(
  'FIREBASE_WEB_API_KEY',
);
const String _firebaseWebAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// API keys and app IDs are injected at build time via `--dart-define` flags
/// so that secrets never live in source control.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return _buildWebOptions();
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _buildAndroidOptions();
      case TargetPlatform.iOS:
        return _buildIosOptions();
      case TargetPlatform.macOS:
        return _buildMacOptions();
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'supply options via dart-define if you target this platform.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'supply options via dart-define if you target this platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static FirebaseOptions _buildAndroidOptions() {
    return FirebaseOptions(
      apiKey: _require(_firebaseAndroidApiKey, 'FIREBASE_ANDROID_API_KEY'),
      appId: _require(_firebaseAndroidAppId, 'FIREBASE_ANDROID_APP_ID'),
      messagingSenderId: _require(
        _firebaseMessagingSenderId,
        'FIREBASE_MESSAGING_SENDER_ID',
      ),
      projectId: _firebaseProjectId,
      storageBucket: _firebaseStorageBucket,
    );
  }

  static FirebaseOptions _buildIosOptions() {
    return FirebaseOptions(
      apiKey: _require(_firebaseIosApiKey, 'FIREBASE_IOS_API_KEY'),
      appId: _require(_firebaseIosAppId, 'FIREBASE_IOS_APP_ID'),
      messagingSenderId: _require(
        _firebaseMessagingSenderId,
        'FIREBASE_MESSAGING_SENDER_ID',
      ),
      projectId: _firebaseProjectId,
      storageBucket: _firebaseStorageBucket,
      iosBundleId: _firebaseIosBundleId,
    );
  }

  static FirebaseOptions _buildMacOptions() {
    return FirebaseOptions(
      apiKey: _require(_firebaseMacosApiKey, 'FIREBASE_MACOS_API_KEY'),
      appId: _require(_firebaseMacosAppId, 'FIREBASE_MACOS_APP_ID'),
      messagingSenderId: _require(
        _firebaseMessagingSenderId,
        'FIREBASE_MESSAGING_SENDER_ID',
      ),
      projectId: _firebaseProjectId,
      storageBucket: _firebaseStorageBucket,
      iosBundleId: _firebaseIosBundleId,
    );
  }

  static FirebaseOptions _buildWebOptions() {
    return FirebaseOptions(
      apiKey: _require(_firebaseWebApiKey, 'FIREBASE_WEB_API_KEY'),
      appId: _require(_firebaseWebAppId, 'FIREBASE_WEB_APP_ID'),
      projectId: _firebaseProjectId,
      messagingSenderId: _firebaseMessagingSenderId,
      storageBucket: _firebaseStorageBucket,
      authDomain: _firebaseAuthDomain,
      measurementId: _firebaseMeasurementId,
    );
  }

  static String _require(String value, String key) {
    if (value.isEmpty) {
      throw StateError(
        'Missing $key dart-define. Pass --dart-define=$key=VALUE at build time.',
      );
    }
    return value;
  }
}
