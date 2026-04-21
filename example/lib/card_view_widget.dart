import 'package:checkout_flow_flutter_sdk/checkout_flow_flutter_sdk.dart';
import 'package:flutter/material.dart';

class CheckoutCardView extends StatefulWidget {
  const CheckoutCardView({
    super.key,
    required this.paymentConfig,
    this.onReady,
    this.onTokenized,
    this.onFetchedSessionData,
    this.onValidInput,
    this.onError,
    this.onHeightChanged,
  });

  final PaymentConfig paymentConfig;
  final void Function()? onReady;
  final void Function(CardTokenResult)? onTokenized;
  final void Function(String)? onFetchedSessionData;
  final void Function(bool)? onValidInput;
  final void Function(PaymentErrorResult)? onError;
  final void Function(double)? onHeightChanged;

  @override
  State<CheckoutCardView> createState() => _CheckoutCardViewState();
}

class _CheckoutCardViewState extends State<CheckoutCardView> {
  @override
  Widget build(BuildContext context) {
    return CheckoutFlowCardView(
      paymentConfig: widget.paymentConfig,
      cardConfig: CardConfig(showRememberMe: true),
      // loader: const Center(child: CircularProgressIndicator()),
      // onReady: () {
      //   widget.onReady?.call();
      // },
      // onValidInput: (bool valid) {
      //   // Note: This may not fire in real-time due to SDK limitations
      //   widget.onValidInput?.call(valid);
      // },
      // onCardBinChanged: (CardMetadata bin) {
      //   ConsoleLogger.success(
      //     '[Flow-Card] Card bin changed: ${bin.toString()}',
      //   );
      // },
      // onHeightChanged: (double height) {
      //   widget.onHeightChanged?.call(height);
      // },
    );
  }
}

// Card View in Bottom sheet -------------------------------------------------
Future<T?> kShowAddNewCardBottomSheet<T>(
  BuildContext context, {
  required PaymentConfig paymentConfig,
  Function(bool)? canPay,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) =>
        _AddCardViewBody(paymentConfig: paymentConfig, canPay: canPay),
  );
}

class _AddCardViewBody extends StatelessWidget {
  const _AddCardViewBody({required this.canPay, required this.paymentConfig});

  final Function(bool)? canPay;
  final PaymentConfig paymentConfig;

  @override
  Widget build(BuildContext context) {
    // return GestureDetector(
    //   onTap: () => FocusScope.of(context).unfocus(),
    //   behavior: HitTestBehavior.opaque,
    //   child: Padding(
    //     padding: EdgeInsets.only(
    //       bottom: MediaQuery.of(context).viewInsets.bottom,
    //     ),
    //     child: SingleChildScrollView(
    //       child: Column(
    //         mainAxisSize: MainAxisSize.min,
    //         mainAxisAlignment: MainAxisAlignment.end,
    //         children: [
    //           CheckoutCardView(paymentConfig: paymentConfig),
    //           ElevatedButton(
    //             onPressed: () async {
    //               final result = await PaymentBridge().tokenizeCard();

    //               ConsoleLogger.success("Tokenized: ${result.token}");
    //             },
    //             style: ElevatedButton.styleFrom(
    //               backgroundColor: Colors.blue,
    //               foregroundColor: Colors.white,
    //               disabledBackgroundColor: Colors.grey,
    //             ),
    //             child: Text('Add Card'),
    //           ),
    //           const SizedBox(height: 32),
    //         ],
    //       ),
    //     ),
    //   ),
    // );

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Drag Handle
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  height: 5,
                  width: 45,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                // ---> THE FIX: Add a 10px margin top here <---
                const SizedBox(height: 20),

                // 2. Component Content
                ClipRRect(
                  child: CheckoutCardView(paymentConfig: paymentConfig),
                ),

                SizedBox(
                  width: 320,
                  child: ElevatedButton(
                    onPressed: () async {
                      final result = await PaymentBridge().tokenizeCard();

                      // ConsoleLogger.success("Tokenized: ${result.token}");
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: Text('Add Card'),
                  ),
                ),

                // Large spacer to keep content top-aligned while allowing expansion
                const SizedBox(height: 600),
              ],
            ),
          ),
        );
      },
    );
  }
}
