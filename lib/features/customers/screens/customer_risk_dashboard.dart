import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/customer_service.dart';
import '../../../shared/utils/currency_helper.dart';

class CustomerRiskDashboard
    extends StatefulWidget {
  const CustomerRiskDashboard({
    super.key,
  });

  @override
  State<CustomerRiskDashboard>
      createState() =>
          _CustomerRiskDashboardState();
}

class _CustomerRiskDashboardState
    extends State<CustomerRiskDashboard> {
  bool isLoading = true;

  List<CustomerModel> customers = [];

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    final data =
        await CustomerService.getCustomers();

    if (!mounted) return;

    setState(() {
      customers = data;
      isLoading = false;
    });
  }

  Widget buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),

        borderRadius:
            BorderRadius.circular(
          16,
        ),

        border: Border.all(
          color: color.withValues(
            alpha: 0.15,
          ),
        ),
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          Icon(
            icon,
            size: 30,
            color: color,
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
              color: color,
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(
    title,
    textAlign: TextAlign.center,
    maxLines: 2,
  ),
),
        ],
      ),
    );
  }

  @override
Widget build(
  BuildContext context,
) {

  //////////////////////////////////////////////////
  // BLOCKED CUSTOMERS
  //////////////////////////////////////////////////

  final int blockedCustomers =
      customers
          .where(
            (customer) =>
                customer.isBlocked,
          )
          .length;

  //////////////////////////////////////////////////
  // HIGH RISK CUSTOMERS
  // Risk >= 70%
  //////////////////////////////////////////////////

  final int highRiskCustomers =
      customers.where(
    (customer) {

      if (customer.creditLimit <= 0) {
        return false;
      }

      final double utilization =
          (customer.outstandingBalance /
                  customer.creditLimit) *
              100;

      return utilization >= 70;
    },
  ).length;

  //////////////////////////////////////////////////
  // OVERDUE CUSTOMERS
  //////////////////////////////////////////////////

  final int overdueCustomers =
      customers
          .where(
            (customer) =>
                customer.hasOverdueDebt,
          )
          .length;

  //////////////////////////////////////////////////
  // CUSTOMERS WITH DEBT
  //////////////////////////////////////////////////

  final int customersWithDebt =
      customers
          .where(
            (customer) =>
                customer.outstandingBalance >
                0,
          )
          .length;

  //////////////////////////////////////////////////
  // RISK CUSTOMER LIST
  //////////////////////////////////////////////////

  final List<CustomerModel>
      riskCustomers =
      customers.where(
    (customer) {

      final double utilization =
          customer.creditLimit > 0
              ? (customer.outstandingBalance /
                      customer.creditLimit) *
                  100
              : 0;

      return utilization >= 70 ||
          customer.hasOverdueDebt ||
          customer.isBlocked;
    },
  ).toList();

  //////////////////////////////////////////////////
  // SORT BY HIGHEST RISK
  //////////////////////////////////////////////////

  riskCustomers.sort(
    (a, b) {

      final double riskA =
          a.creditLimit > 0
              ? (a.outstandingBalance /
                      a.creditLimit) *
                  100
              : 0;

      final double riskB =
          b.creditLimit > 0
              ? (b.outstandingBalance /
                      b.creditLimit) *
                  100
              : 0;

      return riskB.compareTo(
        riskA,
      );
    },
  );

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  return Scaffold(
    appBar: AppBar(
      title: const Text(
        'Customer Risk Dashboard',
      ),
    ),

    body: isLoading
        ? const Center(
            child:
                CircularProgressIndicator(),
          )
        : RefreshIndicator(
            onRefresh:
                loadCustomers,

            child: ListView(
              padding:
                  const EdgeInsets.all(
                16,
              ),

              children: [
                  //////////////////////////////////////////////////
// METRICS
//////////////////////////////////////////////////

GridView.count(
  shrinkWrap: true,
  physics:
      const NeverScrollableScrollPhysics(),

  crossAxisCount: 2,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,

  childAspectRatio: 0.95,

  children: [
    buildMetricCard(
      title: 'High Risk',
      value: highRiskCustomers.toString(),
      icon: Icons.warning,
      color: Colors.orange,
    ),

    buildMetricCard(
      title: 'Blocked',
      value: blockedCustomers.toString(),
      icon: Icons.block,
      color: Colors.red,
    ),

    buildMetricCard(
      title: 'Overdue',
      value: overdueCustomers.toString(),
      icon: Icons.schedule,
      color: Colors.purple,
    ),

    buildMetricCard(
      title: 'Debtors',
      value: customersWithDebt.toString(),
      icon: Icons.account_balance_wallet,
      color: Colors.blue,
    ),
  ],
),

const SizedBox(
  height: 24,
),

//////////////////////////////////////////////////
// RISK CUSTOMERS
//////////////////////////////////////////////////

const Text(
  'Risk Customers',
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(
  height: 12,
),

if (riskCustomers.isEmpty)
  const Card(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Center(
        child: Text(
          'No risk customers found',
        ),
      ),
    ),
  ),

...riskCustomers.map(
  (customer) {

    final riskPercent =
        customer.creditLimit > 0
            ? (customer.outstandingBalance /
                    customer.creditLimit) *
                100
            : 0;

    final String riskLabel;
    final Color riskColor;

    if (riskPercent >= 100) {
      riskLabel = 'HIGH';
      riskColor = Colors.red;
    } else if (riskPercent >= 70) {
      riskLabel = 'MEDIUM';
      riskColor = Colors.orange;
    } else {
      riskLabel = 'LOW';
      riskColor = Colors.green;
    }

    return Card(
      elevation: 2,
      child: ListTile(
        contentPadding:
            const EdgeInsets.all(12),

        leading: CircleAvatar(
          radius: 26,
          child: Text(
            customer.fullName[0]
                .toUpperCase(),
          ),
        ),

        title: Text(
          customer.fullName,
          style: const TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const SizedBox(
              height: 4,
            ),

            Text(
              'Risk Score: ${riskPercent.toStringAsFixed(0)}%',
            ),

            Text(
              'Overdue Days: ${customer.overdueDays}',
            ),

            const SizedBox(
              height: 6,
            ),

            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color:
                    riskColor.withValues(
                  alpha: 0.15,
                ),
                borderRadius:
                    BorderRadius.circular(
                  20,
                ),
              ),
              child: Text(
                riskLabel,
                style: TextStyle(
                  color: riskColor,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        trailing:
            FutureBuilder<String>(
          future:
              CurrencyHelper.money(
            customer
                .outstandingBalance,
          ),
          builder: (
            context,
            snapshot,
          ) {

            if (!snapshot.hasData) {
              return const SizedBox(
                width: 70,
                child: Center(
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              );
            }

            return Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              children: [

                Text(
                  snapshot.data!,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                if (customer.isBlocked)
                  const Text(
                    'BLOCKED',
                    style: TextStyle(
                      color:
                          Colors.red,
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  },
  ),


             ],
              ),
            ),
    );
  }
}