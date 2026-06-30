import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/customer_service.dart';
import '../services/customer_payment_service.dart';
import '../../../shared/utils/currency_helper.dart';

class CustomerAnalyticsScreen
    extends StatefulWidget {
  const CustomerAnalyticsScreen({
    super.key,
  });

  @override
  State<CustomerAnalyticsScreen>
      createState() =>
          _CustomerAnalyticsScreenState();
}

class _CustomerAnalyticsScreenState
    extends State<CustomerAnalyticsScreen> {
  bool isLoading = true;
  String totalDebtText = '';
  String totalCreditText = '';
  String totalCollectedText = '';

  List<CustomerModel> customers = [];

  double totalDebt = 0;
  double totalCredit = 0;
  double totalCollected = 0;

  int blockedCustomers = 0;
  int highRiskCustomers = 0;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  
  Future<void> loadAnalytics() async {
    final data =
        await CustomerService.getCustomers();

    double debt = 0;
    double credit = 0;

    int blocked = 0;
    int risk = 0;

    for (final customer in data) {
      debt += customer.outstandingBalance;
      credit += customer.totalCredit;

      if (customer.isBlocked) {
        blocked++;
      }

      final calculatedRisk =
    customer.creditLimit > 0
        ? (customer.outstandingBalance /
                customer.creditLimit) *
            100
        : 0;

if (calculatedRisk >= 70) {
  risk++;
}
    }

    final collected =
        await CustomerPaymentService
            .getTotalCollected();
    totalDebtText =
    await CurrencyHelper.money(
  debt,
);

totalCreditText =
    await CurrencyHelper.money(
  credit,
);

totalCollectedText =
    await CurrencyHelper.money(
  collected,
);        

    if (!mounted) return;

    setState(() {
      customers = data;

      totalDebt = debt;
      totalCredit = credit;
      totalCollected = collected;

      blockedCustomers = blocked;
      highRiskCustomers = risk;

      isLoading = false;
    });
  }

  Widget buildCard({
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

          FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(
    value,
    style: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 18,
      color: color,
    ),
  ),
),

const SizedBox(
            height: 6,
          ),

          Text(
            title,
            textAlign:
                TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
Widget build(
  BuildContext context,
) {

  final topDebtors = customers
      .where(
        (c) => c.outstandingBalance > 0,
      )
      .toList();

  topDebtors.sort(
    (a, b) => b.outstandingBalance.compareTo(
      a.outstandingBalance,
    ),
  );

  return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Customer Analytics',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh:
                  loadAnalytics,

              child: ListView(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                children: [
                  //////////////////////////////////////////////////
                  // KPI CARDS
                  //////////////////////////////////////////////////

                  GridView.count(
                    shrinkWrap: true,

                    physics:
                        const NeverScrollableScrollPhysics(),

                    crossAxisCount: 2,

                    crossAxisSpacing:
                        12,

                    mainAxisSpacing:
                        12,

                    childAspectRatio:
                        1.0,

                    children: [
                      buildCard(
                        title:
                            'Customers',
                        value: customers
                            .length
                            .toString(),
                        icon:
                            Icons.people,
                        color:
                            Colors.blue,
                      ),

                      buildCard(
                        title:
                            'Blocked',
                        value:
                            blockedCustomers
                                .toString(),
                        icon:
                            Icons.block,
                        color:
                            Colors.red,
                      ),

                      buildCard(
                        title:
                            'High Risk',
                        value:
                            highRiskCustomers
                                .toString(),
                        icon:
                            Icons.warning,
                        color:
                            Colors.orange,
                      ),

                      buildCard(
  title: 'Outstanding Debt',
  value: totalDebtText,
  icon:
      Icons.account_balance_wallet,
  color: Colors.purple,
),

                      
                    ],
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  //////////////////////////////////////////////////
                  // FINANCIAL SUMMARY
                  //////////////////////////////////////////////////

                  const Text(
                    'Financial Summary',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  Card(
                    child: ListTile(
                      leading:
                          const Icon(
                        Icons.credit_score,
                      ),
                      title: const Text(
                        'Total Credit Issued',
                      ),
                      trailing: Text(
  totalCreditText,
),
                    ),
                  ),

                  Card(
                    child: ListTile(
                      leading:
                          const Icon(
                        Icons.payments,
                      ),
                      title: const Text(
                        'Total Collected',
                      ),
                      trailing: Text(
  totalCollectedText,
),
                    ),
                  ),

                  const SizedBox(
                    height: 24,
                  ),

 //////////////////////////////////////////////////
// TOP DEBTORS
//////////////////////////////////////////////////

const Text(
  'Top Debtors',
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(
  height: 12,
),

...topDebtors.take(10).map(
  (customer) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            customer.fullName[0],
          ),
        ),
        title: Text(
          customer.fullName,
        ),
        subtitle: Text(
          'Risk Score: ${customer.creditLimit > 0 ? ((customer.outstandingBalance / customer.creditLimit) * 100).toStringAsFixed(0) : '0'}%',
        ),
        trailing: FutureBuilder<String>(
          future: CurrencyHelper.money(
            customer.outstandingBalance,
          ),
          builder: (
            context,
            snapshot,
          ) {
            return Text(
              snapshot.data ?? '',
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