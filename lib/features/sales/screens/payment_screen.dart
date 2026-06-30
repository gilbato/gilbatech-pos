import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../models/payment_model.dart';
import '../widgets/payment_card.dart';
import '../widgets/manager_pin_dialog.dart';

class PaymentScreen extends StatefulWidget {
  final double total;
  final String customerId;

  const PaymentScreen({
    super.key,
    required this.total,
    this.customerId = '',
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final amountController = TextEditingController();
  final referenceController = TextEditingController();

  String currency = '';
  PaymentMethod selectedMethod = PaymentMethod.cash;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    loadSettings();

    amountController.text =
        widget.total.toStringAsFixed(2);
  }

  Future<void> loadSettings() async {
    try {
      final settings =
          await SettingsService.getCurrencySettings();

      if (!mounted) return;

      setState(() {
        currency =
            settings['currencySymbol'] ??
            'TSh';
      });
    } catch (_) {}
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
      ),
    );
  }

  Future<void> completePayment() async {
    try {
      setState(() {
        isProcessing = true;
      });

      final amount =
          double.tryParse(
                amountController.text,
              ) ??
              0;

      if (amount <= 0) {
        showMessage('Invalid amount');
        return;
      }

      if (selectedMethod ==
          PaymentMethod.credit) {
        final approved =
            await ManagerPinDialog.show(
          context,
          permission: 'Approve Credit',
        );

        if (!approved) return;
      }

      final payment = PaymentModel(
        method: selectedMethod,
        amount: amount,
        reference:
            referenceController.text,
        customerId:
            widget.customerId,
        createdAt: DateTime.now(),
      );

      if (!mounted) return;

      Navigator.pop(
        context,
        payment,
      );
    } catch (_) {
      showMessage(
        'Payment failed',
      );
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  Widget methodCard({
    required PaymentMethod method,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 12,
      ),
      child: PaymentCard(
        icon: icon,
        title: title,
        subtitle: subtitle,
        selected:
            selectedMethod ==
            method,
        onTap: () {
          setState(() {
            selectedMethod =
                method;
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(
      BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(
        0xFFF5F7FA,
      ),

      appBar: AppBar(
        title:
            const Text(
          'Payment',
        ),
        centerTitle: true,
      ),

      body:
          SingleChildScrollView(
        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(
          children: [

            methodCard(
              method:
                  PaymentMethod.cash,
              icon:
                  Icons.payments,
              title:
                  'Cash',
              subtitle:
                  'Cash payment',
            ),

            methodCard(
              method:
                  PaymentMethod.mobileMoney,
              icon:
                  Icons.phone_android,
              title:
                  'Mobile',
              subtitle:
                  'M-Pesa / Telebirr',
            ),

            methodCard(
              method:
                  PaymentMethod.bank,
              icon:
                  Icons.account_balance,
              title:
                  'Bank',
              subtitle:
                  'Transfer',
            ),

            methodCard(
              method:
                  PaymentMethod.credit,
              icon:
                  Icons.credit_score,
              title:
                  'Credit',
              subtitle:
                  'Customer debt',
            ),

            const SizedBox(
              height: 20,
            ),

            TextField(
              controller:
                  amountController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Amount',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            TextField(
              controller:
                  referenceController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Reference',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            SizedBox(
              width:
                  double.infinity,
              height: 55,
              child:
                  ElevatedButton(
                onPressed:
                    isProcessing
                        ? null
                        : completePayment,

                child:
                    isProcessing
                        ? const CircularProgressIndicator()
                        : const Text(
                            'COMPLETE PAYMENT',
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}