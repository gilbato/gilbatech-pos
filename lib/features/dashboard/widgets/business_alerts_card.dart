import 'package:flutter/material.dart';

import '../models/dashboard_summary_model.dart';
import '../utils/dashboard_constants.dart';

class BusinessAlertsCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const BusinessAlertsCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final alerts = <Widget>[];

    //////////////////////////////////////////////////
    // LOW STOCK
    //////////////////////////////////////////////////

    if (summary.lowStockCount > 0) {
      alerts.add(
        _AlertTile(
          icon: Icons.inventory_2_outlined,
          color: Colors.orange,
          title: 'Low Stock Warning',
          description:
              '${summary.lowStockCount} product(s) require restocking.',
        ),
      );
    }

    //////////////////////////////////////////////////
    // OUTSTANDING CREDIT
    //////////////////////////////////////////////////

    if (summary.outstandingCredit > 0) {
      alerts.add(
        _AlertTile(
          icon: Icons.account_balance_wallet,
          color: Colors.red,
          title: 'Outstanding Debt',
          description:
              '${summary.currencySymbol} '
              '${summary.outstandingCredit.toStringAsFixed(2)} '
              'is currently outstanding.',
        ),
      );
    }

    //////////////////////////////////////////////////
    // OVERDUE CREDIT
    //////////////////////////////////////////////////

    if (summary.overdueCredit > 0) {
      alerts.add(
        _AlertTile(
          icon: Icons.schedule,
          color: Colors.deepOrange,
          title: 'Overdue Credit',
          description:
              '${summary.currencySymbol} '
              '${summary.overdueCredit.toStringAsFixed(2)} '
              'is overdue and requires collection.',
        ),
      );
    }

    //////////////////////////////////////////////////
    // HIGH RISK CUSTOMERS
    //////////////////////////////////////////////////

    if (summary.highRiskCustomers > 0) {
      alerts.add(
        _AlertTile(
          icon: Icons.person_off,
          color: Colors.red,
          title: 'High Risk Customers',
          description:
              '${summary.highRiskCustomers} customer(s) are classified as high risk.',
        ),
      );
    }

    //////////////////////////////////////////////////
    // BLACKLISTED CUSTOMERS
    //////////////////////////////////////////////////

    if (summary.blockedCustomers > 0) {
      alerts.add(
        _AlertTile(
          icon: Icons.block,
          color: Colors.black87,
          title: 'Blacklisted Customers',
          description:
              '${summary.blockedCustomers} customer(s) are currently blacklisted.',
        ),
      );
    }

    //////////////////////////////////////////////////
    // CREDIT ALERTS
    //////////////////////////////////////////////////

    for (final alert in summary.alerts) {
      alerts.add(
        _AlertTile(
          icon: Icons.warning_amber,
          color: Colors.red,
          title: alert.alertType,
          description:
              '${alert.customerName} (${alert.customerPhone})\n'
              '${alert.message}',
        ),
      );
    }

    //////////////////////////////////////////////////
    // NO ALERTS
    //////////////////////////////////////////////////

    if (alerts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration:
            DashboardConstants.cardDecoration(),
        child: const Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Business is operating normally. No active alerts.',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    //////////////////////////////////////////////////
    // ALERT CARD
    //////////////////////////////////////////////////

    return Container(
      padding: const EdgeInsets.all(20),
      decoration:
          DashboardConstants.cardDecoration(),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.notifications_active,
                color: Colors.red,
              ),
              SizedBox(width: 8),
              Text(
                'BUSINESS ALERTS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          ...alerts,
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// ALERT TILE
//////////////////////////////////////////////////

class _AlertTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _AlertTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration: BoxDecoration(
        color:
            color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
            BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color:
              color.withValues(
            alpha: 0.15,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration:
                BoxDecoration(
              color:
                  color.withValues(
                alpha: 0.15,
              ),
              shape:
                  BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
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
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  description,
                  style: TextStyle(
                    color:
                        Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}