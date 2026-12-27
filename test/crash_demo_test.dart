import 'package:crashlytics_demo/crash_scenarios.dart';
import 'package:crashlytics_demo/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('lists every scenario and a tap throws', (tester) async {
    await tester.pumpWidget(const CrashDemoApp());
    for (final scenario in crashScenarios) {
      expect(find.text(scenario.title), findsOneWidget);
    }
    await tester.tap(find.text('StateError'));
    expect(tester.takeException(), isStateError);
  });

  test('each scenario fails with its own error type', () async {
    expect(showShippingCity, throwsA(isA<TypeError>()));
    expect(showFirstCartItem, throwsStateError);
    expect(payWithUnavailableService, throwsA(isA<PlatformException>()));
    await expectLater(loadInvalidPrice(), throwsFormatException);
  });
}
