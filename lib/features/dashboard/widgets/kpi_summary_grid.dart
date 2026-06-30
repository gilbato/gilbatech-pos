import 'package:flutter/material.dart';

import '../models/dashboard_summary_model.dart';

class KpiSummaryGrid extends StatelessWidget {
  final DashboardSummaryModel summary;

  const KpiSummaryGrid({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _card(
          icon: Icons.point_of_sale,
          title: 'Today Sales',
          value: summary.formattedTodaySales,
        ),
        _card(
          icon: Icons.inventory_2,
          title: 'Products',
          value:
              summary.totalProducts.toString(),
        ),
        _card(
          icon: Icons.people,
          title: 'Customers',
          value: summary
              .totalCustomers
              .toString(),
        ),
        _card(
          icon: Icons.notifications,
          title: 'Alerts',
          value: summary
              .notifications
              .toString(),
        ),
      ],
    );
  }

  Widget _card({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 8),

            Text(
              title,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            Flexible(
              child: Text(
                value,
                maxLines: 2,
                overflow:
                    TextOverflow.ellipsis,
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}