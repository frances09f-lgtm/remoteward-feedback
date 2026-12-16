/// Preview mode lets the UI be walked through when no Firebase project is
/// wired into the build. It is off unless the build passes
/// `--dart-define=PREVIEW_MODE=true`, so a release build with a real
/// `firebase_config.dart` never shows it.
const bool kPreviewMode =
    bool.fromEnvironment('PREVIEW_MODE', defaultValue: false);
