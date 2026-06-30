import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dashboard_summary_model.dart';
import '../utils/dashboard_constants.dart';

class PaymentBreakdownCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const PaymentBreakdownCard({
    super.key,
    required this.summary,
  });

  String money(double amount) {
    return '${summary.currencySymbol} '
        '${NumberFormat('#,##0.00').format(amount)}';
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        title: 'Cash',
        value: money(summary.todayCash),
        icon: Icons.payments_rounded,
        color: Colors.green,
      ),
      (
        title: 'Mobile',
        value: money(summary.todayMobile),
        icon: Icons.phone_android_rounded,
        color: Colors.blue,
      ),
      (
        title: 'Bank',
        value: money(summary.todayBank),
        icon: Icons.account_balance_rounded,
        color: Colors.indigo,
      ),
      (
        title: 'Card',
        value: money(summary.todayCard),
        icon: Icons.credit_card_rounded,
        color: Colors.deepPurple,
      ),
      (
        title: 'Credit Sales',
        value: money(summary.creditSales),
        icon: Icons.receipt_long_rounded,
        color: Colors.orange,
      ),
      (
        title: 'Outstanding',
        value: money(summary.outstandingCredit),
        icon: Icons.warning_amber_rounded,
        color: Colors.red,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: DashboardConstants.cardDecoration(),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          Row(
            children: const [
              Icon(
                Icons.account_balance_wallet_rounded,
                color:
                    DashboardConstants.primary,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PAYMENT BREAKDOWN',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                    letterSpacing: .5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // GRID
          //////////////////////////////////////////////////

          GridView.builder(
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(),

            itemCount: items.length,

            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,

              // Fixed height
              mainAxisExtent: 190,
            ),

            itemBuilder: (context, index) {
              final item = items[index];

              return _PaymentTile(
                title: item.title,
                value: item.value,
                icon: item.icon,
                color: item.color,
              );
            },
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// PAYMENT TILE
//////////////////////////////////////////////////

class _PaymentTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _PaymentTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color:
            color.withValues(alpha: 0.08),

        borderRadius:
            BorderRadius.circular(22),

        border: Border.all(
          color:
              color.withValues(alpha: 0.15),
        ),
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 60,
            height: 60,

            decoration: BoxDecoration(
              color:
                  color.withValues(
                alpha: 0.15,
              ),
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),

          const SizedBox(height: 16),

          //////////////////////////////////////////////////
          // VALUE
          //////////////////////////////////////////////////

          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,

              child: Text(
                value,
                textAlign:
                    TextAlign.center,

                maxLines: 1,

                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          Text(
            title,
            textAlign:
                TextAlign.center,

            maxLines: 2,

            overflow:
                TextOverflow.ellipsis,

            style: const TextStyle(
              fontSize: 15,
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}