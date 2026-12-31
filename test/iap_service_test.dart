import 'package:flutter_test/flutter_test.dart';
import 'package:sparkio/services/iap_service.dart';

void main() {
  group('PurchaseVerification.fromResponse', () {
    test('uses the expiry date sent by the server', () {
      final result = PurchaseVerification.fromResponse({
        'valid': true,
        'expiryTimeMillis': '1800000000000',
      });
      expect(result.check, PurchaseCheck.valid);
      expect(result.expiresAt?.millisecondsSinceEpoch, 1800000000000);
    });

    test('keeps the purchase when the server could not check it', () {
      expect(
        PurchaseVerification.fromResponse({
          'valid': false,
          'reason': 'api_error',
        }).check,
        PurchaseCheck.unavailable,
      );
      expect(
        PurchaseVerification.fromResponse(null).check,
        PurchaseCheck.unavailable,
      );
    });

    test('rejects an expired purchase', () {
      expect(
        PurchaseVerification.fromResponse({
          'valid': false,
          'expiryTimeMillis': '1000',
        }).check,
        PurchaseCheck.invalid,
      );
    });
  });
}
