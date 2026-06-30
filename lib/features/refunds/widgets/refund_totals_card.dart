import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

class RefundTotalsCard extends StatelessWidget {
  final double subtotal;
  final double tax;
  final double discount;
  final double refundTotal;

  const RefundTotalsCard({
    super.key,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.refundTotal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            //////////////////////////////////////////////////
            // HEADER
            //////////////////////////////////////////////////

            Row(
              children: [

                CircleAvatar(
                  radius: 22,
                  backgroundColor:
                      theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.receipt_long,
                    color:
                        theme.colorScheme.primary,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Text(
                        'Refund Totals',
                        style: theme
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        'Financial summary of this refund',
                        style: theme
                            .textTheme
                            .bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            //////////////////////////////////////////////////
            // TOTALS
            //////////////////////////////////////////////////

            _currencyRow(
              'Subtotal',
              subtotal,
              icon:
                  Icons.shopping_bag_outlined,
            ),

            _currencyRow(
              'Tax',
              tax,
              icon:
                  Icons.account_balance_outlined,
            ),

            _currencyRow(
              'Discount',
              discount,
              icon:
                  Icons.discount_outlined,
            ),

            const Padding(
              padding:
                  EdgeInsets.symmetric(
                vertical: 14,
              ),
              child: Divider(),
            ),

            //////////////////////////////////////////////////
            // GRAND TOTAL
            //////////////////////////////////////////////////

            _currencyRow(
              'Refund Total',
              refundTotal,
              icon:
                  Icons.payments_outlined,
              highlight: true,
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // CURRENCY ROW
  //////////////////////////////////////////////////

  Widget _currencyRow(
    String title,
    double amount, {
    required IconData icon,
    bool highlight = false,
  }) {
    return FutureBuilder<String>(
      future: CurrencyHelper.money(
        amount,
      ),
      builder: (_, snapshot) {
        return _row(
          title,
          snapshot.data ?? '...',
          icon: icon,
          highlight: highlight,
        );
      },
    );
  }

  //////////////////////////////////////////////////
  // DISPLAY ROW
  //////////////////////////////////////////////////

  Widget _row(
    String title,
    String value, {
    required IconData icon,
    bool highlight = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight
            ? Colors.green.shade50
            : Colors.grey.shade50,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? Colors.green.shade300
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [

          CircleAvatar(
            radius: 18,
            backgroundColor: highlight
                ? Colors.green.shade100
                : Colors.blue.shade50,
            child: Icon(
              icon,
              size: 18,
              color: highlight
                  ? Colors.green
                  : Colors.blue,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    highlight
                        ? FontWeight.bold
                        : FontWeight.w600,
              ),
            ),
          ),

          AnimatedDefaultTextStyle(
            duration:
                const Duration(
              milliseconds: 250,
            ),
            style: TextStyle(
              fontSize:
                  highlight ? 22 : 17,
              fontWeight:
                  FontWeight.bold,
              color: highlight
                  ? Colors.green.shade700
                  : Colors.black87,
            ),
            child: Text(value),
          ),
        ],
      ),
    );
  }
}