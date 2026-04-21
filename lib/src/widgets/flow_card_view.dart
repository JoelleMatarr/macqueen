import 'package:checkout_flow_flutter_sdk/checkout_flow_flutter_sdk.dart';
import 'package:flutter/material.dart';

/// CheckoutFlowCardView - Complete card payment widget with all callbacks
///
/// This widget provides a complete card payment solution with:
/// - Loading state management (shows loader until card view is ready)
/// - Payment success/error handling
/// - Token and session data callbacks
///
/// **Note on Validation:**
/// The Checkout.com SDK validates card input when you attempt to tokenize/submit.
/// The `onValidInput` callback will fire based on SDK feedback, but real-time
/// validation is not available. Enable your pay button after `onReady` fires,
/// then handle validation errors via the `onError` callback.
///
/// Example usage:
/// ```dart
/// bool _isReady = false;
///
/// CheckoutFlowCardView(
///   paymentConfig: config,
///   onReady: () => setState(() => _isReady = true),
///   onCardTokenized: (result) => print('Token: ${result.token}'),
///   onSessionData: (sessionData) => _submitToBackend(sessionData),
///   onPaymentSuccess: (result) => _showSuccess(result.paymentId),
///   onError: (error) => _showError(error.errorMessage),
/// )
///
/// Enable pay button after ready
/// ElevatedButton(
///   onPressed: _isReady ? _handlePayment : null,
///   child: Text('Pay'),
/// )
/// ```
/// 
 class CheckoutFlowCardView extends StatefulWidget {
  final PaymentConfig paymentConfig;
  final CardConfig cardConfig;

  const CheckoutFlowCardView({
    super.key,
    required this.paymentConfig,
    this.cardConfig = const CardConfig(),
  });

  @override
  State<CheckoutFlowCardView> createState() => _CheckoutFlowCardViewState();
}

class _CheckoutFlowCardViewState extends State<CheckoutFlowCardView> {
  final PaymentBridge _bridge = PaymentBridge();
  static final GlobalKey _nativeKey = GlobalKey(); 
  
  double _height = 180.0; 
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _bridge.initialize();
    _bridge.onHeightChanged = (h) {
      if (mounted && h > 0) {
        // We use a slight delay or curve to make the expansion feel natural
        setState(() => _height = h);
      }
    };
    _bridge.onCardReady = () => setState(() => _isReady = true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.linear, // Linear is better for keeping sync with native expansion
      height: _height,
      alignment: Alignment.topCenter, // CRITICAL: Keeps the top fixed
      child: RepaintBoundary(
        child: CardNativeView(
          key: _nativeKey,
          paymentConfig: widget.paymentConfig,
          cardConfig: widget.cardConfig,
        ),
      ),
    );
  }
}