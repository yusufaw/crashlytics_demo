import 'dart:async';

import 'package:crashlytics_demo/crash_scenarios.dart';
import 'package:crashlytics_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a crashing scenario shows Crashed and is reported', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final reported = <Object>[];
    await tester.pumpWidget(
      CrashDemoApp(reportError: (e, s, r) async => reported.add(e)),
    );
    for (final scenario in crashScenarios) {
      expect(find.text(scenario.title), findsOneWidget);
    }

    await tester.tap(find.text('StateError'));
    await tester.pumpAndSettle();

    expect(reported.single, isStateError);
    expect(find.textContaining('Crashed at'), findsOneWidget);
    expect(find.textContaining('No element'), findsOneWidget);
  });

  testWidgets('a fixed scenario shows No crash and is not reported', (
    tester,
  ) async {
    final reported = <Object>[];
    await tester.pumpWidget(
      CrashDemoApp(
        scenarios: [
          CrashScenario('Fixed bug', 'Returns a city', () => 'PARIS'),
        ],
        reportError: (e, s, r) async => reported.add(e),
      ),
    );

    await tester.tap(find.text('Fixed bug'));
    await tester.pumpAndSettle();

    expect(reported, isEmpty);
    expect(find.textContaining('No crash at'), findsOneWidget);
    expect(find.textContaining('returned PARIS'), findsOneWidget);
  });

  test('each scenario fails with its own error type', () async {
    expect(showShippingCity, throwsA(isA<TypeError>()));
    expect(showFirstCartItem, throwsStateError);
    await expectLater(loadInvalidPrice(), throwsFormatException);
    expect(showLastGalleryPhoto, throwsRangeError);
    expect(readUserAge, throwsA(isA<TypeError>()));
    expect(readSessionToken, throwsA(isA<Error>()));
    expect(addFavoriteTag, throwsUnsupportedError);
    expect(removeSoldOutItems, throwsConcurrentModificationError);
    expect(decodeOrderResponse, throwsFormatException);
    await expectLater(fetchInventory(), throwsA(isA<TimeoutException>()));
    expect(applyCoupon, throwsA(isA<CouponExpiredException>()));
  });

  test('the payment scenario handles an unavailable service', () {
    expect(
      payWithUnavailableService(),
      'Payment unavailable: PAYMENT_UNAVAILABLE',
    );
  });
}
