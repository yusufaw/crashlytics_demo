import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

import 'crash_scenarios.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Reads google-services.json (Android) and GoogleService-Info.plist (iOS).
  await Firebase.initializeApp();

  // Errors caught by Flutter, such as those thrown in button handlers.
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Everything else, such as uncaught async errors.
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(const CrashDemoApp());
}

class CrashDemoApp extends StatelessWidget {
  const CrashDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crashlytics Demo',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      home: Scaffold(
        appBar: AppBar(title: const Text('Crashlytics Demo')),
        body: ListView(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Tap a scenario, then fully close and reopen the app to send '
                'the report. The app stays open after an error.',
              ),
            ),
            for (final scenario in crashScenarios)
              ListTile(
                leading: const Icon(Icons.bug_report),
                title: Text(scenario.title),
                subtitle: Text(scenario.description),
                onTap: scenario.run,
              ),
          ],
        ),
      ),
    );
  }
}
