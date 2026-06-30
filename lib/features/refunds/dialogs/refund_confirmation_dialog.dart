import 'package:flutter/material.dart';

import '../models/refund_summary_model.dart';

class RefundConfirmationDialog extends StatelessWidget {
  final RefundSummaryModel summary;

  const RefundConfirmationDialog({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Confirm Refund',
      ),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          _row(
            'Products',
            summary.totalProducts.toString(),
          ),

          _row(
            'Quantity',
            summary.totalQuantity.toString(),
          ),

          _row(
            'Refund Amount',
            summary.refundAmount.toStringAsFixed(2),
          ),

          _row(
            'Profit Loss',
            summary.refundProfit.toStringAsFixed(2),
          ),

          _row(
            'Restore Inventory',
            summary.restoreInventory
                ? 'YES'
                : 'NO',
          ),

          _row(
            'Reverse Credit',
            summary.reverseCustomerCredit
                ? 'YES'
                : 'NO',
          ),
        ],
      ),

      actions: [

        TextButton(
          onPressed: () =>
              Navigator.pop(
            context,
            false,
          ),
          child: const Text(
            'Cancel',
          ),
        ),

        FilledButton(
          onPressed: () =>
              Navigator.pop(
            context,
            true,
          ),
          child: const Text(
            'Process Refund',
          ),
        ),
      ],
    );
  }

  Widget _row(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        children: [

          Expanded(
            child: Text(
              title,
            ),
          ),

          Text(
            value,
            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}