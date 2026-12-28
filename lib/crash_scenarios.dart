import 'dart:async';
import 'dart:convert';

/// Deliberate bugs that produce distinct Crashlytics issues.
///
/// Each [run] either throws (the bug is still there) or returns a value that
/// the app shows as proof that the scenario no longer crashes.
class CrashScenario {
  const CrashScenario(this.title, this.description, this.run);

  final String title;
  final String description;
  final FutureOr<Object?> Function() run;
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
    'Payment unavailable',
    'Calls a payment service that is not available',
    payWithUnavailableService,
  ),
  CrashScenario(
    'Async error',
    'Parses an invalid price after a delay',
    loadInvalidPrice,
  ),
  CrashScenario(
    'RangeError',
    'Opens the 4th photo of a 3-photo gallery',
    showLastGalleryPhoto,
  ),
  CrashScenario(
    'Type cast error',
    'Reads an age that the API sent as text',
    readUserAge,
  ),
  CrashScenario(
    'LateInitializationError',
    'Uses a session token before login',
    readSessionToken,
  ),
  CrashScenario(
    'UnsupportedError',
    'Adds a tag to a read-only tag list',
    addFavoriteTag,
  ),
  CrashScenario(
    'ConcurrentModificationError',
    'Removes sold-out items while looping over the cart',
    removeSoldOutItems,
  ),
  CrashScenario(
    'JSON FormatException',
    'Decodes a truncated order response',
    decodeOrderResponse,
  ),
  CrashScenario(
    'TimeoutException',
    'Waits for a slow inventory service',
    fetchInventory,
  ),
  CrashScenario(
    'Custom exception',
    'Checks out with an expired coupon',
    applyCoupon,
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

/// Minimal stand-in for the payment SDK, which reports its own availability.
class PaymentService {
  const PaymentService({this.isAvailable = true});

  final bool isAvailable;

  String pay(String orderId) {
    if (!isAvailable) {
      return 'Payment for $orderId failed: service not available';
    }
    return 'Paid $orderId';
  }
}

const _paymentService = PaymentService(isAvailable: false);

/// An unavailable service is an expected condition, so the failure is returned
/// to the caller instead of escaping as an error.
String payWithUnavailableService() => _paymentService.pay('order-42');

Future<double> loadInvalidPrice() async {
  await Future<void>.delayed(const Duration(milliseconds: 300));
  return double.parse('12,50 USD');
}

String showLastGalleryPhoto() {
  final photos = ['beach.jpg', 'city.jpg', 'forest.jpg'];
  return photos[3];
}

int readUserAge() {
  final Map<String, Object?> json = {'name': 'Demo user', 'age': '29'};
  return json['age'] as int;
}

late String _sessionToken;

String readSessionToken() => 'Bearer $_sessionToken';

List<String> addFavoriteTag() {
  const tags = ['sale', 'new'];
  tags.add('favorite');
  return tags;
}

List<String> removeSoldOutItems() {
  final cart = ['shirt', 'shoes (sold out)', 'hat'];
  for (final item in cart) {
    if (item.contains('sold out')) cart.remove(item);
  }
  return cart;
}

Map<String, dynamic> decodeOrderResponse() {
  const body = '{"orderId": 42, "items": [';
  return jsonDecode(body) as Map<String, dynamic>;
}

Future<int> fetchInventory() {
  return Future<int>.delayed(
    const Duration(milliseconds: 800),
    () => 12,
  ).timeout(const Duration(milliseconds: 200));
}

class CouponExpiredException implements Exception {
  const CouponExpiredException(this.code);

  final String code;

  @override
  String toString() => 'CouponExpiredException: coupon $code has expired';
}

double applyCoupon() {
  final expiresAt = DateTime(2024, 1, 1);
  if (DateTime.now().isAfter(expiresAt)) {
    throw const CouponExpiredException('NEWYEAR24');
  }
  return 0.2;
}
