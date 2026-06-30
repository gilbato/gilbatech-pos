
import 'package:flutter/material.dart';

class CreditDashboardScreen
    extends StatelessWidget {

  const CreditDashboardScreen({
    super.key,
  });

  Widget metricCard({

    required String title,

    required String value,

    required IconData icon,

  }) {

    return Card(

      child: Padding(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(

          mainAxisSize:
              MainAxisSize.min,

          children: [

            Icon(icon),

            const SizedBox(
              height: 12,
            ),

            Text(
              title,
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              value,
              style:
                  const TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Credit Dashboard',
        ),
      ),

      body: GridView.count(

        padding:
            const EdgeInsets.all(
          16,
        ),

        crossAxisCount: 2,

        crossAxisSpacing: 12,

        mainAxisSpacing: 12,

        children: [

          metricCard(
            title:
                'Outstanding',
            value:
                '0.00',
            icon:
                Icons.account_balance,
          ),

          metricCard(
            title:
                'Overdue',
            value:
                '0.00',
            icon:
                Icons.warning,
          ),

          metricCard(
            title:
                'Customers',
            value:
                '0',
            icon:
                Icons.people,
          ),

          metricCard(
            title:
                'Loans',
            value:
                '0',
            icon:
                Icons.credit_score,
          ),

          metricCard(
            title:
                'Today',
            value:
                '0.00',
            icon:
                Icons.today,
          ),

          metricCard(
            title:
                'Month',
            value:
                '0.00',
            icon:
                Icons.calendar_month,
          ),
        ],
      ),
    );
  }
}

