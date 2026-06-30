import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

import '../models/refund_summary_model.dart';

class RefundSummaryCard extends StatelessWidget {
  final RefundSummaryModel summary;

  const RefundSummaryCard({
    super.key,
    required this.summary,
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
                    Icons.analytics_outlined,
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
                        'Refund Summary',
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
                        'Refund analysis and operational impact',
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
            // KPIs
            //////////////////////////////////////////////////

            Row(
              children: [

                Expanded(
                  child: _kpi(
                    context,
                    icon: Icons.inventory_2_outlined,
                    title: 'Products',
                    value:
                        summary.totalProducts.toString(),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _kpi(
                    context,
                    icon: Icons.shopping_cart_outlined,
                    title: 'Quantity',
                    value:
                        summary.totalQuantity.toString(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [

                Expanded(
                  child: _currencyKpi(
                    context,
                    icon: Icons.payments_outlined,
                    title: 'Refund',
                    amount:
                        summary.refundAmount,
                    highlight: true,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _currencyKpi(
                    context,
                    icon: Icons.trending_down,
                    title: 'Profit Loss',
                    amount:
                        summary.refundProfit,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Divider(
              color: Colors.grey.shade300,
            ),

            const SizedBox(height: 18),

            //////////////////////////////////////////////////
            // OPTIONS
            //////////////////////////////////////////////////

            _statusTile(
              icon:
                  Icons.inventory_2_outlined,
              title:
                  'Restore Inventory',
              subtitle:
                  'Returned products will increase stock.',
              enabled:
                  summary.restoreInventory,
            ),

            const SizedBox(height: 12),

            _statusTile(
              icon:
                  Icons.account_balance_wallet_outlined,
              title:
                  'Reverse Customer Credit',
              subtitle:
                  'Outstanding customer balance will be adjusted.',
              enabled:
                  summary
                      .reverseCustomerCredit,
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // CURRENCY KPI
  //////////////////////////////////////////////////

  Widget _currencyKpi(
    BuildContext context, {
    required IconData icon,
    required String title,
    required double amount,
    bool highlight = false,
  }) {
    return FutureBuilder<String>(
      future: CurrencyHelper.money(amount),
      builder: (_, snapshot) {
        return _kpi(
          context,
          icon: icon,
          title: title,
          value: snapshot.data ?? '...',
          highlight: highlight,
        );
      },
    );
  }

  //////////////////////////////////////////////////
  // KPI CARD
  //////////////////////////////////////////////////

  Widget _kpi(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight
            ? Colors.green.shade50
            : Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? Colors.green.shade300
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [

          Icon(
            icon,
            color: highlight
                ? Colors.green
                : Theme.of(context)
                    .colorScheme
                    .primary,
          ),

          const SizedBox(height: 10),

          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize:
                  highlight ? 20 : 18,
              fontWeight:
                  FontWeight.bold,
              color: highlight
                  ? Colors.green.shade700
                  : Colors.black87,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // STATUS TILE
  //////////////////////////////////////////////////

  Widget _statusTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool enabled,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: enabled
            ? Colors.green.shade50
            : Colors.grey.shade100,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: enabled
              ? Colors.green.shade300
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [

          CircleAvatar(
            radius: 20,
            backgroundColor: enabled
                ? Colors.green.shade100
                : Colors.grey.shade300,
            child: Icon(
              icon,
              color: enabled
                  ? Colors.green
                  : Colors.grey.shade700,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            enabled
                ? Icons.check_circle
                : Icons.cancel_outlined,
            color: enabled
                ? Colors.green
                : Colors.grey,
            size: 28,
          ),
        ],
      ),
    );
  }
}