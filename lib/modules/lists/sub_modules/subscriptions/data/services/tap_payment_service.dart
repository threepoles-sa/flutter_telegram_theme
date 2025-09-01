// payment_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:checkout_flutter/checkout_flutter.dart';
import 'package:crypto/crypto.dart';

class TapPaymentService {
  // Generate Tap HMAC hash (required by SDK)
  String generateTapHash({
    required String publicKey,
    required String secretKey,
    required double amount,
    required String currency,
    String postUrl = '',
    String transactionReference = '',
  }) {
    final Uint8List key = utf8.encode(secretKey);
    final String formattedAmount = amount.toStringAsFixed(2);
    final String toBeHashed = 'x_publickey$publicKey'
        'x_amount$formattedAmount'
        'x_currency$currency'
        'x_transaction$transactionReference'
        'x_post$postUrl';
    final Hmac hmacSha256 = Hmac(sha256, key);
    final Digest digest = hmacSha256.convert(utf8.encode(toBeHashed));
    return digest.toString();
  }

  // Start the Tap Checkout SDK with the provided config
  Future<void> startCheckoutWithConfig({
    required Map<String, dynamic> checkoutConfig,
    required Function(String success) onSuccess,
    required Function(String error) onError,
    required Function() onClose,
    required Function() onReady,
    required Function() onCancel,
  }) async {
    await startCheckout(
      configurations: checkoutConfig,
      onSuccess: onSuccess,
      onError: onError,
      onClose: onClose,
      onReady: onReady,
      onCancel: onCancel,
    );
  }
}