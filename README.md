# Crashlytics Demo

A small Flutter app with deliberate bugs, used to send test crashes to Firebase Crashlytics for
RepoSentinel. Use it with a test Firebase project only.

## Connect Firebase (once)

No Firebase CLI needed. In your test Firebase project, register the apps and download their config:

- Android (`com.reposentinel.crashlytics_demo`): save `google-services.json` to `android/app/`.
- iOS (`com.reposentinel.crashlyticsDemo`): add `GoogleService-Info.plist` to the Runner target in
  Xcode (`ios/Runner/`).

`Firebase.initializeApp()` reads these files at launch. Enable Crashlytics in the console.

## Send a crash

1. Run `fvm flutter run` and tap a scenario, or tap **Run all**.
2. Each scenario shows **Crashed** (with the error) or **No crash** once its bug is fixed. Crashes
   are sent to Crashlytics as fatal errors.
3. If a report does not arrive, fully close the app and reopen it from the home screen.
4. On iOS, upload the build's dSYM, or the crashes stay unprocessed:
   `ios/Pods/FirebaseCrashlytics/upload-symbols -gsp ios/Runner/GoogleService-Info.plist -p ios build/ios/Debug-iphonesimulator/Runner.app.dSYM`
5. Open Crashlytics in the Firebase console and wait a few minutes.
