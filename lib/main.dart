import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

import 'crash_scenarios.dart';

/// Sends an error from a scenario to the crash reporter.
typedef ErrorReporter =
    Future<void> Function(Object error, StackTrace stack, String reason);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Reads google-services.json (Android) and GoogleService-Info.plist (iOS).
  await Firebase.initializeApp();

  // Errors caught by Flutter outside the scenarios, such as build errors.
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Everything else, such as uncaught async errors.
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(
    CrashDemoApp(
      reportError: (error, stack, reason) => FirebaseCrashlytics.instance
          .recordError(error, stack, reason: reason, fatal: true),
    ),
  );
}

class CrashDemoApp extends StatelessWidget {
  const CrashDemoApp({
    super.key,
    this.scenarios = crashScenarios,
    this.reportError = _ignoreError,
  });

  final List<CrashScenario> scenarios;
  final ErrorReporter reportError;

  static Future<void> _ignoreError(Object e, StackTrace s, String r) async {}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crashlytics Demo',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      home: ScenarioListPage(scenarios: scenarios, reportError: reportError),
    );
  }
}

/// What happened the last time a scenario ran.
sealed class ScenarioStatus {
  const ScenarioStatus();
}

class NotRun extends ScenarioStatus {
  const NotRun();
}

class Running extends ScenarioStatus {
  const Running();
}

class Crashed extends ScenarioStatus {
  const Crashed(this.error, this.at);

  final Object error;
  final DateTime at;
}

class NoCrash extends ScenarioStatus {
  const NoCrash(this.result, this.at);

  final Object? result;
  final DateTime at;
}

class ScenarioListPage extends StatefulWidget {
  const ScenarioListPage({
    super.key,
    required this.scenarios,
    required this.reportError,
  });

  final List<CrashScenario> scenarios;
  final ErrorReporter reportError;

  @override
  State<ScenarioListPage> createState() => _ScenarioListPageState();
}

class _ScenarioListPageState extends State<ScenarioListPage> {
  late final List<ScenarioStatus> _statuses = List.filled(
    widget.scenarios.length,
    const NotRun(),
  );

  bool get _anyRunning => _statuses.any((s) => s is Running);

  Future<void> _run(int index) async {
    final scenario = widget.scenarios[index];
    setState(() => _statuses[index] = const Running());
    ScenarioStatus status;
    try {
      final result = await scenario.run();
      status = NoCrash(result, DateTime.now());
    } catch (error, stack) {
      status = Crashed(error, DateTime.now());
      debugPrint('[${scenario.title}] crashed: $error');
      await widget.reportError(error, stack, scenario.title);
    }
    if (mounted) setState(() => _statuses[index] = status);
  }

  Future<void> _runAll() async {
    for (var i = 0; i < widget.scenarios.length; i++) {
      await _run(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final crashed = _statuses.whereType<Crashed>().length;
    final fixed = _statuses.whereType<NoCrash>().length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crashlytics Demo'),
        actions: [
          TextButton.icon(
            onPressed: _anyRunning ? null : _runAll,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Run all'),
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Tap a scenario to run it. Each one shows whether it still '
              'crashes; crashes are sent to Crashlytics as fatal errors.\n'
              '$crashed crashing · $fixed no crash · '
              '${widget.scenarios.length - crashed - fixed} not run',
            ),
          ),
          for (var i = 0; i < widget.scenarios.length; i++)
            _ScenarioTile(
              scenario: widget.scenarios[i],
              status: _statuses[i],
              onTap: _statuses[i] is Running ? null : () => _run(i),
            ),
        ],
      ),
    );
  }
}

class _ScenarioTile extends StatelessWidget {
  const _ScenarioTile({
    required this.scenario,
    required this.status,
    required this.onTap,
  });

  final CrashScenario scenario;
  final ScenarioStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (Widget icon, String? line, Color? color) = switch (status) {
      NotRun() => (const Icon(Icons.bug_report), null, null),
      Running() => (
        const SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        'Running…',
        null,
      ),
      Crashed(:final error, :final at) => (
        Icon(Icons.error, color: colors.error),
        'Crashed at ${_time(at)}: ${_firstLine(error)}',
        colors.error,
      ),
      NoCrash(:final result, :final at) => (
        const Icon(Icons.check_circle, color: Colors.green),
        'No crash at ${_time(at)}'
            '${result == null ? '' : ': returned ${_firstLine(result)}'}',
        Colors.green.shade700,
      ),
    };
    return ListTile(
      leading: icon,
      title: Text(scenario.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(scenario.description),
          if (line != null)
            Text(
              line,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
        ],
      ),
      isThreeLine: line != null,
      trailing: const Icon(Icons.play_arrow),
      onTap: onTap,
    );
  }

  static String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  static String _firstLine(Object value) => value.toString().split('\n').first;
}
