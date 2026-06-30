import 'package:flutter/material.dart';

class PaymentEntrySection
    extends StatelessWidget {
  final TextEditingController
      amountController;

  final TextEditingController
      referenceController;

  final bool showReference;

  final VoidCallback onAdd;

  final bool disabled;

  const PaymentEntrySection({
    super.key,
    required this.amountController,
    required this.referenceController,
    required this.showReference,
    required this.onAdd,
    required this.disabled,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller:
              amountController,
          keyboardType:
              TextInputType.number,
          decoration:
              const InputDecoration(
            labelText: 'Amount',
          ),
        ),

        if (showReference)
          Padding(
            padding:
                const EdgeInsets.only(
              top: 10,
            ),
            child: TextField(
              controller:
                  referenceController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Reference Number',
              ),
            ),
          ),

        const SizedBox(
          height: 12,
        ),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed:
                disabled
                    ? null
                    : onAdd,
            child: const Text(
              'ADD PAYMENT',
            ),
          ),
        ),
      ],
    );
  }
}