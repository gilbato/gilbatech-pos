import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

class RefundActionBar extends StatelessWidget {
  final double refundAmount;
  final bool processing;

  final VoidCallback onCancel;
  final VoidCallback onPreview;
  final VoidCallback onProcess;

  const RefundActionBar({
    super.key,
    required this.refundAmount,
    required this.processing,
    required this.onCancel,
    required this.onPreview,
    required this.onProcess,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              color: Colors.black.withValues(
                alpha: 0.08,
              ),
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            //////////////////////////////////////////////////
            // REFUND SUMMARY
            //////////////////////////////////////////////////

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius:
                    BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.green.shade300,
                ),
              ),
              child: Row(
                children: [

                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        Colors.green.shade100,
                    child: const Icon(
                      Icons.payments_outlined,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        Text(
                          'Refund Total',
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        SizedBox(height: 2),

                        Text(
                          'Amount to be refunded',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  FutureBuilder<String>(
                    future: CurrencyHelper.money(
                      refundAmount,
                    ),
                    builder: (_, snapshot) {
                      return Text(
                        snapshot.data ?? "...",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Colors.green.shade700,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

           //////////////////////////////////////////////////
// ACTION BUTTONS
//////////////////////////////////////////////////

Row(
  children: [

    //////////////////////////////////////////////////
    // CANCEL
    //////////////////////////////////////////////////

    SizedBox(
      width: 56,
      height: 56,
      child: IconButton.filledTonal(
        tooltip: 'Cancel',
        onPressed: processing
            ? null
            : onCancel,
        icon: const Icon(
          Icons.close_rounded,
        ),
      ),
    ),

    const SizedBox(width: 10),

    //////////////////////////////////////////////////
    // PREVIEW
    //////////////////////////////////////////////////

    SizedBox(
      width: 56,
      height: 56,
      child: IconButton.filledTonal(
        tooltip: 'Preview Receipt',
        onPressed: processing
            ? null
            : onPreview,
        icon: const Icon(
          Icons.receipt_long_rounded,
        ),
      ),
    ),

    const SizedBox(width: 14),

    //////////////////////////////////////////////////
    // PROCESS REFUND
    //////////////////////////////////////////////////

    Expanded(
      child: FilledButton.icon(
        onPressed: processing || refundAmount <= 0
            ? null
            : onProcess,

        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(16),
          ),
        ),

        icon: processing
            ? const SizedBox(
                width: 20,
                height: 20,
                child:
                    CircularProgressIndicator(
                  strokeWidth: 2.5,
                ),
              )
            : const Icon(
                Icons.check_circle_rounded,
              ),

        label: Text(
          processing
              ? 'Processing Refund...'
              : 'Process Refund',
          style: const TextStyle(
            fontSize: 16,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),
    ),
  ],
),
          ],
        ),
      ),
    );
  }
}