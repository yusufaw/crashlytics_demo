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

1. Run `fvm flutter run` and tap a scenario.
2. Fully close the app and reopen it from the home screen.
3. Open Crashlytics in the Firebase console and wait a few minutes.
