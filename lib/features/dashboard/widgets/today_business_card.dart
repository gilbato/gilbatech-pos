
import 'package:flutter/material.dart';

import '../models/dashboard_summary_model.dart';
import '../utils/dashboard_constants.dart';

class TodayBusinessCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const TodayBusinessCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: DashboardConstants.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ////////////////////////////////////////////////////
          // HEADER
          ////////////////////////////////////////////////////

          Row(
            children: const [
              Icon(
                Icons.analytics_rounded,
                color: DashboardConstants.primary,
                size: 24,
              ),
              SizedBox(width: 10),
              Text(
                "TODAY'S BUSINESS",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .8,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          ////////////////////////////////////////////////////
          // SALES LABEL
          ////////////////////////////////////////////////////

          const Text(
            'Total Sales',
            style: TextStyle(
              color: DashboardConstants.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          ////////////////////////////////////////////////////
          // SALES VALUE
          ////////////////////////////////////////////////////

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              summary.formattedTodaySales,
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                height: 1,
              ),
            ),
          ),

          const SizedBox(height: 28),

          ////////////////////////////////////////////////////
          // RESPONSIVE KPI GRID
          ////////////////////////////////////////////////////

          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth =
                  (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: tileWidth,
                    child: _ModernMetricTile(
                      title: 'Profit',
                      value: summary.formattedTodayProfit,
                      icon: Icons.trending_up_rounded,
                      color: DashboardConstants.success,
                    ),
                  ),

                  SizedBox(
                    width: tileWidth,
                    child: _ModernMetricTile(
                      title: 'Transactions',
                      value: summary.todayTransactions
                          .toString(),
                      icon: Icons.receipt_long_rounded,
                      color: DashboardConstants.primary,
                    ),
                  ),

                  SizedBox(
                    width: tileWidth,
                    child: _ModernMetricTile(
                      title: 'Status',
                      value: 'Live',
                      icon:
                          Icons.wifi_tethering_rounded,
                      color: Colors.orange,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// RESPONSIVE KPI TILE
////////////////////////////////////////////////////////////

class _ModernMetricTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _ModernMetricTile({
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
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withValues(alpha: .12),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: .15),
            ),
            child: Icon(
              icon,
              color: color,
              size: 26,
            ),
          ),

          const SizedBox(height: 16),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color:
                  DashboardConstants.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

