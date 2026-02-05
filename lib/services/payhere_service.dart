import 'dart:convert';
import 'package:crypto/crypto.dart';

/// PayHere Payment Service
/// Handles PayHere sandbox payment integration
class PayHereConfig {
  // PayHere Sandbox Credentials
  // IMPORTANT: Replace these with your actual PayHere sandbox credentials from:
  // https://sandbox.payhere.lk/merchant/admin
  static const String merchantId = '1231406'; // Replace with your Merchant ID
  static const String merchantSecret = 'OTc3OTMzODY2MzE0MDIwNzc1OTE0MjY0MzQ0MjQzODYxNzIwMzM0'; // Replace with your Merchant Secret
  
  // Sandbox mode - set to false for production
  static const bool isSandbox = true;

  // Generate MD5 hash for payment verification
  static String generateHash({
    required String orderId,
    required double amount,
    required String currency,
  }) {
    final amountFormatted = amount.toStringAsFixed(2);
    final amountFormattedHash = md5.convert(utf8.encode(amountFormatted)).toString().toUpperCase();
    
    final hashString = '$merchantId$orderId$amountFormattedHash$currency${md5.convert(utf8.encode(merchantSecret)).toString().toUpperCase()}';
    
    return md5.convert(utf8.encode(hashString)).toString().toUpperCase();
  }

  // Create payment object for PayHere SDK
  static Map<String, dynamic> createPaymentObject({
    required String orderId,
    required String itemDescription,
    required double amount,
    String currency = "USD",
    required String firstName,
    required String lastName,
    required String email,
    String phone = "",
    String address = "N/A",
    String city = "Colombo",
    String country = "Sri Lanka",
  }) {
    return {
      "sandbox": isSandbox,
      "merchant_id": merchantId,
      "notify_url": "https://your-server.com/payhere/notify", // Server callback URL (optional for sandbox)
      "order_id": orderId,
      "items": itemDescription,
      "amount": amount.toStringAsFixed(2),
      "currency": currency,
      "first_name": firstName,
      "last_name": lastName,
      "email": email,
      "phone": phone,
      "address": address,
      "city": city,
      "country": country,
    };
  }
}

class PayHereResult {
  final bool success;
  final String? paymentId;
  final String? message;

  PayHereResult({
    required this.success,
    this.paymentId,
    this.message,
  });

  @override
  String toString() {
    return 'PayHereResult(success: $success, paymentId: $paymentId, message: $message)';
  }
}
