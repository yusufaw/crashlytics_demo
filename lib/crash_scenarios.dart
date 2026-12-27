import 'package:flutter/services.dart';

/// Deliberate bugs that produce distinct Crashlytics issues.
class CrashScenario {
  const CrashScenario(this.title, this.description, this.run);

  final String title;
  final String description;
  final void Function() run;
}

const crashScenarios = [
  CrashScenario(
    'Null check error',
    'Opens a profile for a user who has no address',
    showShippingCity,
  ),
  CrashScenario(
    'StateError',
    'Reads the first item of an empty cart',
    showFirstCartItem,
  ),
  CrashScenario(
    'PlatformException',
    'Calls a payment service that fails',
    payWithUnavailableService,
  ),
  CrashScenario(
    'Async error',
    'Parses an invalid price after a delay',
    loadInvalidPrice,
  ),
];

class UserProfile {
  const UserProfile({required this.name, this.city});

  final String name;
  final String? city;
}

String showShippingCity() {
  const user = UserProfile(name: 'Demo user');
  return user.city!.toUpperCase();
}

String showFirstCartItem() {
  final cart = <String>[];
  return cart.first;
}

void payWithUnavailableService() {
  throw PlatformException(
    code: 'PAYMENT_UNAVAILABLE',
    message: 'Payment service is not available',
  );
}

Future<double> loadInvalidPrice() async {
  await Future<void>.delayed(const Duration(milliseconds: 300));
  return double.parse('12,50 USD');
}
