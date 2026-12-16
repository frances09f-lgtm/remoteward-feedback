# Design choices, challenges and next steps

## Design choices

**One accent, one card, one motion language.** The UI uses a single indigo
accent on near-white surfaces, 18-22px radii and a soft shadow only on things
that can be pressed or that hold content. Mobbin's cleanest onboarding flows get
their polish from restraint rather than decoration, so the app has no gradients
behind content, no drop shadows on text and no colour used for its own sake.

**One page, three steps.** The form is a single screen whose body swaps between
steps with an `AnimatedSwitcher` (fade + 6% horizontal drift) and a progress rail
that fills as you advance. Pushing three routes would have meant three app bars
and a back stack the user has to reason about; instead the system back button
moves one step back through `PopScope`, and the step change is animated in place.

**State in BLoCs, not in widgets.** `AuthBloc` owns the session and the
device-owner rule, `FeedbackFormBloc` owns the draft, the validation and the
submit, and `EntriesCubit` owns the list and the gated export. Widgets only
render state and dispatch events, so the flow can be reasoned about (and tested)
without the widget tree.

**Storage behind a service layer.** `sqflite` sits behind `FeedbackDao` (SQL
only) and `FeedbackRepository` (files, MediaStore, CSV). The BLoCs never see a
query or a path, which is what makes the media and export steps swappable later.

**MediaStore through a small platform channel.** `media_store_plus` exists, but
the requirement is a handful of lines of Kotlin and doing it in `MainActivity`
avoids a dependency that has not tracked recent Android Gradle plugin releases.
On API 29+ the file is inserted into `MediaStore.Downloads` with
`RELATIVE_PATH = Downloads/RemoteWard Feedback` and `IS_PENDING` set while it is
written, so no storage permission is requested at all. Below API 29 it falls
back to the legacy Downloads directory plus a media scan.

**Device owner is a first-class concept.** The first Google account to sign in
is written to a single-row `device_owner` table; any other account is signed out
immediately and told which account owns the device. That is stricter than
"remember the last user" and matches the brief's "restricted to the
authenticated device owner".

**Firebase configuration is one file.** `lib/core/config/firebase_config.dart`
holds the project values, and `Firebase.initializeApp` is called with explicit
options. That removes the `google-services` Gradle plugin, keeps the build
reproducible, and means pointing the app at another Firebase project is a
single-file change.

## Challenges

**Google Sign-In without a Firebase project.** The app is complete, but a
working Google sign-in needs a Firebase Android app whose SHA-1 matches the
release key. Until that exists, the login screen says so plainly, and a
`PREVIEW_MODE` build lets the rest of the flow be exercised. The code path is
the same one used once the values are in place.

**Media persistence across the flow.** `image_picker` hands back files in a cache
directory that Android can clear at any time, so every attachment is copied into
app storage the moment it is picked and only moved to Downloads at submit. That
also means the CSV's Media Links point at the final Downloads locations, not at
temporary paths.

**CSV correctness.** Descriptions contain commas, quotes and newlines. The
builder normalises line endings and quotes a cell only when it needs it, which
is covered by a unit test.

**Biometric fallback.** `local_auth` reports different failures per OEM. The
gate treats "no hardware / nothing enrolled" as a blocking state with a clear
message, and allows the device credential as the password path the brief asks
for, rather than silently exporting.

## If there were more time

- Move the draft into a persisted store so a process death mid-form does not
  lose the report.
- Compress images before they go to Downloads, and generate video thumbnails.
- A real Firebase project with App Check, plus a sync path so feedback reaches
  the team instead of only living on the device.
- Golden-image tests for the three steps, and an integration test that drives
  the whole flow on a device.
- Share the CSV through the system sheet as well as writing it to Downloads.
