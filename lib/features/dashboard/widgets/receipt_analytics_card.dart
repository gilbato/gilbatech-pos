import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dashboard_summary_model.dart';
import '../utils/dashboard_constants.dart';

class ReceiptAnalyticsCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const ReceiptAnalyticsCard({
    super.key,
    required this.summary,
  });

  String money(double value) {
    return '${summary.currencySymbol} '
        '${NumberFormat('#,##0.00').format(value)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: DashboardConstants.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          Row(
            children: const [
              Icon(
                Icons.receipt_long,
                color: DashboardConstants.primary,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'RECEIPT ANALYTICS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),

            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,

            // More vertical space
            childAspectRatio: 0.72,

            children: [
              _MetricTile(
                title: 'Tax Collected',
                value: money(summary.taxCollected),
                icon: Icons.percent,
                color: Colors.blue,
              ),

              _MetricTile(
                title: 'Discounts',
                value: money(summary.discountsGiven),
                icon: Icons.discount,
                color: Colors.orange,
              ),

              _MetricTile(
                title: 'Items Sold',
                value: summary.itemsSold.toString(),
                icon: Icons.shopping_bag,
                color: Colors.green,
              ),

              _MetricTile(
                title: 'Refunds',
                value: summary.refundedSales.toString(),
                icon: Icons.undo,
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// METRIC TILE
//////////////////////////////////////////////////

class _MetricTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),

          const Spacer(),

          //////////////////////////////////////////////////
          // VALUE
          //////////////////////////////////////////////////

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DashboardConstants.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}