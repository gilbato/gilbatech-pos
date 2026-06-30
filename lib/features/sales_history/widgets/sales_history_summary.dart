import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SalesHistorySummary extends StatelessWidget {
  final int transactionCount;
  final double totalSales;
  final String currency;

  const SalesHistorySummary({
    super.key,
    required this.transactionCount,
    required this.totalSales,
    required this.currency,
  });

  String formatMoney(double value) {
    return NumberFormat(
      '#,##0.00',
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black12,
      margin: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 4,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          18,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        child: Row(
          children: [
            //////////////////////////////////////////////////
            // TRANSACTIONS
            //////////////////////////////////////////////////

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.receipt_long,
                    size: 28,
                    color: Colors.blue,
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    'Transactions',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(
                    transactionCount.toString(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            //////////////////////////////////////////////////
            // DIVIDER
            //////////////////////////////////////////////////

            Container(
              width: 1,
              height: 70,
              color: Colors.grey.shade300,
            ),

            //////////////////////////////////////////////////
            // SALES VALUE
            //////////////////////////////////////////////////

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.payments,
                    size: 28,
                    color: Colors.green,
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    'Sales Value',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(
                    '$currency ${formatMoney(totalSales)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}