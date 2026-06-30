import 'package:flutter/material.dart';

class CustomerCreditWarningDialog {
  static Future<bool> show(
    BuildContext context, {
    required String customerName,
    required String outstandingBalance,
    required int activeLoans,
    required int overdueLoans,
  }) async {
    final result =
        await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Customer Credit History',
          ),

          content: Column(
            mainAxisSize:
                MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Customer: $customerName',
              ),

              const SizedBox(
                height: 10,
              ),

              Text(
                'Outstanding Balance:',
              ),

              Text(
                outstandingBalance,
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              Text(
                'Active Loans: $activeLoans',
              ),

              Text(
                'Overdue Loans: $overdueLoans',
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child:
                  const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child:
                  const Text('Continue'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}