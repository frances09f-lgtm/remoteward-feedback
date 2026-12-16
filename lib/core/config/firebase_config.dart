import 'package:firebase_core/firebase_core.dart';

/// One place to swap the Firebase project configuration.
///
/// Every Firebase value the app needs lives in this file. To point the app at a
/// Firebase project, replace the placeholders below with the values from that
/// project's `google-services.json` (project_info + client[0]) and the OAuth
/// *web* client id from Authentication > Google > Web SDK configuration.
///
/// Keeping the configuration here means the Android build needs no
/// `google-services` Gradle plugin: Firebase is started with explicit options,
/// so switching projects is a single-file edit.
class FirebaseConfig {
  const FirebaseConfig._();

  static const String apiKey = 'REPLACE_WITH_FIREBASE_API_KEY';
  static const String appId = 'REPLACE_WITH_FIREBASE_ANDROID_APP_ID';
  static const String messagingSenderId = 'REPLACE_WITH_FIREBASE_SENDER_ID';
  static const String projectId = 'REPLACE_WITH_FIREBASE_PROJECT_ID';
  static const String storageBucket = 'REPLACE_WITH_FIREBASE_STORAGE_BUCKET';

  /// OAuth web client id for the same Firebase project. Google Sign-In asks
  /// Google for an ID token against this client; Firebase Auth verifies it.
  static const String googleWebClientId = 'REPLACE_WITH_GOOGLE_WEB_CLIENT_ID';

  static bool get isConfigured =>
      !apiKey.startsWith('REPLACE_WITH') &&
      !appId.startsWith('REPLACE_WITH') &&
      !projectId.startsWith('REPLACE_WITH') &&
      !googleWebClientId.startsWith('REPLACE_WITH');

  static FirebaseOptions get options => const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: storageBucket,
      );
}
