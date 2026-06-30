import 'package:flutter/material.dart';

import 'collection_performance_screen.dart';
import 'credit_aging_screen.dart';
import 'credit_dashboard_screen.dart';
import 'customer_credit_profile_screen.dart';
import 'top_debtors_screen.dart';

class CreditManagementScreen
    extends StatelessWidget {

  const CreditManagementScreen({
    super.key,
  });

  Widget menuCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Widget screen,
  }) {

    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => screen,
            ),
          );
        },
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
          'Credit Management',
        ),
      ),

      body: ListView(

        padding:
            const EdgeInsets.all(
          16,
        ),

        children: [

          menuCard(
            context: context,
            title:
                'Credit Dashboard',
            icon:
                Icons.dashboard,
            screen:
                const CreditDashboardScreen(),
          ),

          menuCard(
            context: context,
            title:
                'Customer Credit Profile',
            icon:
                Icons.person,
            screen:
                const CustomerCreditProfileScreen(),
          ),

          menuCard(
            context: context,
            title:
                'Top Debtors',
            icon:
                Icons.people_alt,
            screen:
                const TopDebtorsScreen(),
          ),

          menuCard(
            context: context,
            title:
                'Credit Aging Report',
            icon:
                Icons.schedule,
            screen:
                const CreditAgingScreen(),
          ),

          menuCard(
            context: context,
            title:
                'Collection Performance',
            icon:
                Icons.analytics,
            screen:
                const CollectionPerformanceScreen(),
          ),
        ],
      ),
    );
  }
}