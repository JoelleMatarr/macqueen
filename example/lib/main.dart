import 'dart:io';

import 'package:checkout_flow_flutter_sdk/checkout_flow_flutter_sdk.dart';
import 'package:example/apple_pay_button.dart';
import 'package:example/card_view_widget.dart';
import 'package:example/dismiss_keyboard.dart';
import 'package:example/google_pay_button.dart';
import 'package:flutter/material.dart';

// Google Pay Configuration
const String paymentSessionId = 'ps_3CeabyK5elh62YrK1FLlQuggWNX';
const String paymentSessionSecret = 'pss_5f0db742-b066-4322-a8b9-47bcb5e3515f';
const String publicKey = 'pk_sbox_zxmkbjyj4ec7liyyup23gjfsga#';

// Payment configuration
final _paymentConfig = PaymentConfig(
  paymentSessionId: paymentSessionId,
  paymentSessionSecret: paymentSessionSecret,
  publicKey: publicKey,
  environment: PaymentEnvironment.sandbox,

  appearance: AppearanceConfig(
    borderRadius: 8,
    colorTokens: ColorTokens(
      colorAction: 0XFF00639E,
      colorPrimary: 0XFF111111,
      colorBorder: 0XFFCCCCCC,
      colorFormBorder: 0XFFCCCCCC,
    ),
  ),
);

//* Create a new payment session every time the open the card sheet

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return DismissKeyboard(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Payment Integration',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        builder: (context, child) {
          return GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: child,
          );
        },
        home: const PaymentScreen(),
      ),
    );
  }
}

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Payment Integration Demo')),
      // REMOVE THE bottomSheet: PaymentBtn(...) line here!
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text("Some Data Upper the Card", textAlign: TextAlign.center),
            ),

            // Card component handles its own height perfectly now
            CheckoutFlowCardView(
              paymentConfig: _paymentConfig,
              cardConfig: const CardConfig(showRememberMe: true),
            ),

            const SizedBox(height: 20),
            const Text("Some Data Below the Card", textAlign: TextAlign.center),
            const SizedBox(height: 40),

            // The ONLY button
            ElevatedButton(
              onPressed: () async {
                final result = await PaymentBridge().submit(PaymentMethod.card);
                print("Token: ${result.token.token}");
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey[900],
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Pay With Card'),
            ),
          ],
        ),
      ),
    );
  }
}