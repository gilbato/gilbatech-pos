import 'package:flutter/material.dart';

class RefundSuccessDialog extends StatelessWidget {
  final String receiptNumber;

  final double refundAmount;

  const RefundSuccessDialog({
    super.key,
    required this.receiptNumber,
    required this.refundAmount,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(
        Icons.check_circle,
        color: Colors.green,
        size: 60,
      ),

      title: const Text(
        'Refund Successful',
      ),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          Text(
            receiptNumber,
            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            refundAmount
                .toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),

      actions: [

        FilledButton(
          onPressed: () =>
              Navigator.pop(
            context,
          ),
          child: const Text(
            'Done',
          ),
        ),
      ],
    );
  }
}