import 'package:cloud_functions/cloud_functions.dart';
import '../models/order_model.dart';
import 'firebase_service.dart';

/// Client-side payment gateway orchestration supporting Moyasar / Tap Payments
/// (Mada, Apple Pay, Visa, MasterCard) and Cash on Delivery (COD).
///
/// SECURITY RULE:
/// An online order is NEVER marked `paid` directly by the Flutter client.
/// Only the server-side `paymentWebhook` Cloud Function (verified via HMAC /
/// gateway API check) transitions `paymentStatus` to `paid`.
class PaymentLaunchResult {
  final bool initiated;
  final String? paymentUrl;
  final String? paymentRef;
  final String paymentStatus; // cod_pending | pending | paid
  final String? errorMessage;

  const PaymentLaunchResult({
    required this.initiated,
    this.paymentUrl,
    this.paymentRef,
    required this.paymentStatus,
    this.errorMessage,
  });
}

class PaymentService {
  /// Initiates a Moyasar or Tap hosted/Apple Pay checkout session via backend.
  /// Falls back cleanly to a pending status in Preview Mode.
  Future<PaymentLaunchResult> initiatePayment({
    required OrderModel order,
    required String method, // mada | apple_pay | card | cod
  }) async {
    if (method == 'cod') {
      return const PaymentLaunchResult(
        initiated: true,
        paymentStatus: 'cod_pending',
      );
    }

    if (!FirebaseService.isInitialized) {
      return PaymentLaunchResult(
        initiated: true,
        paymentStatus: 'pending',
        paymentRef: 'PREVIEW-${order.orderNumber}',
      );
    }

    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'createPaymentSession',
      );
      final response = await callable.call<Map<String, dynamic>>({
        'orderId': order.id,
        'method': method,
      });
      final data = Map<String, dynamic>.from(response.data);
      return PaymentLaunchResult(
        initiated: true,
        paymentUrl: data['paymentUrl']?.toString(),
        paymentRef: data['paymentRef']?.toString(),
        paymentStatus: 'pending',
      );
    } catch (e) {
      return PaymentLaunchResult(
        initiated: false,
        paymentStatus: 'failed',
        errorMessage: e.toString(),
      );
    }
  }
}
