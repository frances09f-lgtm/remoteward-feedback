# RemoteWard Feedback

Flutter app for the RemoteWard Care internship assignment: an on-device
feedback collector for the device owner.

## What it does

- **Google Sign-In through Firebase Authentication.** The first account to sign
  in claims the device; any other account is signed straight back out, so only
  the authenticated device owner can collect feedback.
- **BLoC architecture** (`flutter_bloc`): `AuthBloc`, `FeedbackFormBloc` and
  `EntriesCubit`, with `equatable` states and no business logic in widgets.
- **Local SQL storage** (`sqflite`) behind a DAO and a repository: a
  `device_owner` table and a `feedback_entries` table, with media stored as a
  JSON array on the row.
- **Dependency injection** with `get_it`, wired once in
  `lib/core/di/injection.dart`.
- **Three-step flow**: reporter details, the issue, media attachments, then a
  thank-you screen that returns to a fresh reporter-details form.
- **Media and CSV in Downloads** through Android's MediaStore (a small
  platform channel in `MainActivity.kt`), with a legacy fallback below
  Android 10. No broad storage permission is requested.
- **CSV export** with the exact columns Device Owner, User Details, Bug/Issue,
  User Device, Description, Media Links, gated behind fingerprint, face or
  screen-lock authentication (`local_auth`).

## Layout

```
lib/
  core/            theme, DI, routing, services (MediaStore, CSV, biometrics,
                   device info), shared widgets
  data/            models, SQLite database + DAO, repository
  features/
    auth/          Google/Firebase sign-in, device-owner rule, login screen
    feedback/      three-step form BLoC, steps, success screen, media picker
    entries/       saved feedback list and the gated CSV export
android/           MainActivity (MediaStore channel), manifest, signing config
```

## Firebase

Every Firebase value lives in `lib/core/config/firebase_config.dart`. Replace the
placeholders with the project's values (from `google-services.json` plus the
OAuth **web** client id) and the app signs in with Google. Nothing else changes,
and no `google-services` Gradle plugin is required.

Without those values the app still runs: sign-in reports that Firebase is not
configured, and a `--dart-define=PREVIEW_MODE=true` build lets you walk the flow.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

CI (`.github/workflows/android.yml`) builds a signed release APK on every push
to `main` and uploads it as an artifact.
