import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/features/checkout/widgets/payment_failed_dialog.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:http/http.dart' as http;

class PaymentScreen extends StatefulWidget {
  final String orderId;
  final double amount;
  final bool isCashOnDelivery;
  final String guestId;
  final String? contactNumber;

  const PaymentScreen({
    Key? key,
    required this.orderId,
    required this.amount,
    required this.isCashOnDelivery,
    required this.guestId,
    this.contactNumber,
  }) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Razorpay _razorpay;
  bool _isProcessing = false;
  String _statusMessage = 'Initializing payment...';

  @override
  void initState() {
    super.initState();
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    // Open Razorpay payment directly with internal order ID
    Future.delayed(const Duration(milliseconds: 500), _startRazorpayPayment);
  }

  /// 🔹 Step 1: Start Razorpay payment directly
  void _startRazorpayPayment() {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Opening payment gateway...';
    });

    try {
      var options = {
        'key': AppConstants.razorpayKey,
        'amount': (widget.amount * 100).toInt(), // Amount in paise
        'currency': 'INR',
        'name': 'My Food Kart',
        'description': 'Order #${widget.orderId}',
        'order_id': widget.orderId, // 🔥 Use your internal order ID directly
        'prefill': {
          'contact': widget.contactNumber ?? '',
          'email': '${widget.guestId}@myfoodkart.co.in',
        },
        'theme': {
          'color': '#FF6347',
          'hide_topbar': false,
        },
        'modal': {
          'ondismiss': () {
            if (kDebugMode) {
              print('🚫 Payment modal dismissed by user');
            }
            _handlePaymentCancelled();
          }
        },
        'retry': {
          'enabled': true,
          'max_count': 3
        },
        'send_sms_hash': true,
        'remember_customer': false,
        'timeout': 300, // 5 minutes
      };

      if (kDebugMode) {
        print('🚀 Starting Razorpay with options:');
        print('   - key: ${AppConstants.razorpayKey}');
        print('   - amount: ${(widget.amount * 100).toInt()} paise (₹${widget.amount})');
        print('   - name: My Food Kart');
        print('   - description: Order #${widget.orderId}');
        print('   - order_id: ${widget.orderId}');
        print('   - prefill: {contact: ${widget.contactNumber}, email: ${widget.guestId}@myfoodkart.co.in}');
      }

      _razorpay.open(options);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Razorpay open error: $e');
      }
      setState(() => _isProcessing = false);
      _showFailureDialog('Failed to open payment gateway: $e');
    }
  }

  /// 🔹 Step 2: Handle payment success
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (kDebugMode) {
      print('✅ Payment Success!');
      print('   - Payment ID: ${response.paymentId}');
      print('   - Order ID: ${response.orderId}');
      print('   - Signature: ${response.signature}');
    }

    setState(() => _statusMessage = 'Payment successful! Updating order...');

    try {
      // Update payment status in backend
      bool isUpdated = await _updatePaymentStatus(
        paymentId: response.paymentId ?? '',
        razorpayOrderId: response.orderId ?? widget.orderId,
        signature: response.signature ?? '',
        status: 'paid',
      );

      if (isUpdated) {
        if (kDebugMode) {
          print('✅ Payment status updated successfully');
          print('🎉 Navigating to success screen');
        }

        // Navigate to success screen
        Get.offAllNamed(
          RouteHelper.getOrderSuccessRoute(
            widget.orderId,
            widget.contactNumber,
          ),
        );
      } else {
        _showFailureDialog('Payment successful but failed to update order status');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating payment: $e');
      }
      _showFailureDialog('Payment successful but failed to update order');
    }
  }

  /// 🔹 Step 3: Handle payment error
  void _handlePaymentError(PaymentFailureResponse response) {
    if (kDebugMode) {
      print('❌ Payment Failed!');
      print('   - Code: ${response.code}');
      print('   - Message: ${response.message}');
      print('   - Description: ${response.error}');
    }

    setState(() => _isProcessing = false);

    String errorMessage = 'Payment failed';

    switch (response.code) {
      case Razorpay.PAYMENT_CANCELLED:
        errorMessage = 'Payment was cancelled by you';
        break;
      case Razorpay.NETWORK_ERROR:
        errorMessage = 'Network error. Please check your internet';
        break;
      case Razorpay.INVALID_OPTIONS:
        errorMessage = 'Invalid payment configuration';
        break;
      case Razorpay.TLS_ERROR:
        errorMessage = 'Security error occurred';
        break;
      default:
        errorMessage = response.message ?? 'Payment failed. Please try again';
    }

    _showFailureDialog(errorMessage);
  }

  /// 🔹 Step 4: Handle payment cancellation
  void _handlePaymentCancelled() {
    if (kDebugMode) {
      print('🚫 Payment cancelled by user');
    }

    setState(() => _isProcessing = false);

    _showFailureDialog('Payment was cancelled');
  }

  /// 🔹 Step 5: Handle external wallet
  void _handleExternalWallet(ExternalWalletResponse response) {
    if (kDebugMode) {
      print('🔵 External Wallet Selected: ${response.walletName}');
    }

    // You can handle external wallet flow here if needed
    Get.snackbar(
      'External Wallet',
      'Selected wallet: ${response.walletName}',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  /// 🔹 Update payment status in backend
  Future<bool> _updatePaymentStatus({
    required String paymentId,
    required String razorpayOrderId,
    required String signature,
    required String status,
  }) async {
    try {
      if (kDebugMode) {
        print('📤 Updating payment status...');
        print('   - order_id: ${widget.orderId}');
        print('   - payment_id: $paymentId');
        print('   - razorpay_order_id: $razorpayOrderId');
        print('   - signature: $signature');
        print('   - payment_status: $status');
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v1/customer/order/payment'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'order_id': widget.orderId,
          'payment_id': paymentId,
          'razorpay_order_id': razorpayOrderId,
          'signature': signature,
          'payment_status': status,
        }),
      );

      if (kDebugMode) {
        print('📦 Update Status Response (${response.statusCode}): ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true ||
            data['success'] == true ||
            data['message']?.toString().toLowerCase().contains('success') == true) {
          return true;
        }
      }

      return false;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Update status error: $e');
      }
      return false;
    }
  }

  /// 🔹 Show failure dialog
  void _showFailureDialog(String message) {
    if (kDebugMode) {
      print('🚨 Showing failure dialog: $message');
    }

    Get.dialog(
      PaymentFailedDialog(
        orderID: widget.orderId,
        orderAmount: widget.amount,
        maxCodOrderAmount: null,
        orderType: 'delivery',
        isCashOnDelivery: widget.isCashOnDelivery,
        guestId: widget.guestId,
      ),
      barrierDismissible: false,
    );
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!_isProcessing) {
          // Show confirmation dialog before going back
          return await _showExitConfirmation();
        }
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Payment',
          onBackPressed: _isProcessing
              ? null
              : () async {
            if (await _showExitConfirmation()) {
              Get.back();
            }
          },
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                Text(
                  _statusMessage,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Order #${widget.orderId}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Amount: ₹${widget.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Please do not close this screen',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 Show exit confirmation dialog
  Future<bool> _showExitConfirmation() async {
    return await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Cancel Payment?'),
        content: const Text(
          'Are you sure you want to cancel this payment? Your order will remain unpaid.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Continue Payment'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Cancel Payment'),
          ),
        ],
      ),
    ) ?? false;
  }
}
