# Turning on Google sign-in

The app builds and runs without Firebase; sign-in is the one thing that needs a
Firebase project. Everything else, including the preview build, works as it is.

## 1. Enable 2-step verification on the Google account

Google Cloud and the Firebase console now refuse access to any account without
2SV ("You must enable MFA to gain access to Firebase"), so this comes first:

myaccount.google.com > Security > 2-Step Verification > turn it on.

## 2. Register the Android app

1. Open https://console.firebase.google.com and pick the project
   (the existing one is `app-testing-2cdba`; a new project works too).
2. Project settings > Your apps > Add app > Android.
3. Package name: `com.ambi.remoteward_feedback`
4. Nickname: RemoteWard Feedback
5. SHA-1: `C4:CA:D9:93:7F:E9:FD:AD:BB:10:56:1B:58:58:40:2D:46:3E:B8:CB`
   (this is the release key the APK is signed with; Google Sign-In fails without
   it, so it has to match exactly)
6. Register app, then download `google-services.json`.

## 3. Turn on the Google provider

Authentication > Get started > Sign-in method > Google > Enable, pick a support
email, save. Then open the Google provider's "Web SDK configuration" and copy
the **Web client ID** - the app needs it to request an ID token.

## 4. Write the values into the app

```bash
python3 tool/apply_google_services.py path/to/google-services.json \
  --web-client-id <web-client-id-from-step-3>
```

That rewrites `lib/core/config/firebase_config.dart`. Nothing else changes: the
build needs no google-services Gradle plugin, and no key or secret is committed.

## 5. Rebuild

Push to `main` (or run the Android build workflow). The login screen drops the
"Firebase is not configured" note and the preview link, and Google sign-in works.

## Notes

- Builds made with `--dart-define=PREVIEW_MODE=true` also show a "Continue in
  preview mode" link, which lets the flow be walked without Firebase. The
  preview link only appears when the config placeholders are still in place.
- The first Google account to sign in becomes the device owner. Any other
  account is signed straight back out, which is the "restricted to the
  authenticated device owner" rule from the brief.
