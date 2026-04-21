import 'dart:async';

import 'package:checkout_flow_flutter_sdk/src/models/card_metadata.dart';
import 'package:checkout_flow_flutter_sdk/src/models/current_payment_type.dart';
import 'package:checkout_flow_flutter_sdk/src/models/session_result.dart';
import 'package:checkout_flow_flutter_sdk/src/utils/console_logger.dart';
import 'package:flutter/services.dart';

import '../models/payment_config.dart';
import '../models/payment_result.dart';
import '../models/saved_card_config.dart';
class PaymentBridge {
  static const MethodChannel _channel = MethodChannel('checkout_bridge');
  
  // Singleton setup
  static final PaymentBridge _instance = PaymentBridge._internal();
  factory PaymentBridge() => _instance;
  
  PaymentBridge._internal() {
    // Initialize immediately on creation
    _initialize();
  }

  bool _isInitialized = false;

  // All callbacks from the junior's code preserved
  Function(CardTokenResult)? onCardTokenized;
  Function(PaymentSuccessResult)? onPaymentSuccess;
  Function(PaymentErrorResult)? onPaymentError;
  Function(String)? onSessionData;
  Function()? onCardReady;
  Function(bool)? onValidationChanged;
  Function(CardMetadata)? onCardBinChanged;
  Function(double)? onHeightChanged;

  void _initialize() {
    if (_isInitialized) return;
    _channel.setMethodCallHandler(_handleMethodCall);
    _isInitialized = true;
  }

  // Explicitly call this if needed, but the singleton handles it
  void initialize() => _initialize();

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    // print('Bridge receiving: ${call.method}'); // Debug log
    switch (call.method) {
      case 'heightChanged':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        onHeightChanged?.call((args['height'] as num).toDouble());
        break;
      case 'cardReady':
        onCardReady?.call();
        break;
      case 'validationChanged':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        onValidationChanged?.call(args['isValid'] as bool);
        break;
      case 'cardTokenized':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        onCardTokenized?.call(CardTokenResult.fromMap(args));
        break;
      case 'sessionDataReady':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        onSessionData?.call(args['sessionData'] as String);
        break;
      case 'paymentSuccess':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        onPaymentSuccess?.call(PaymentSuccessResult.fromMap(args));
        break;
      case 'paymentError':
        final args = Map<String, dynamic>.from(call.arguments as Map);
        onPaymentError?.call(PaymentErrorResult.fromMap(args));
        break;
    }
  }

  // Actions
  Future<void> tokenizeCard() async => await _channel.invokeMethod('tokenizeCard');
  Future<void> getSessionData() async => await _channel.invokeMethod('getSessionData');
  
  Future<SessionResult> submit(PaymentMethod type) async {
    final tComp = Completer<CardTokenResult>();
    final sComp = Completer<String>();

    onCardTokenized = (r) => tComp.complete(r);
    onSessionData = (d) => sComp.complete(d);

    await getSessionData();
    return SessionResult(token: await tComp.future, sessionData: await sComp.future);
  }
}