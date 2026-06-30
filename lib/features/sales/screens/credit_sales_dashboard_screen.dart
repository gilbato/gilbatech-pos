import 'package:flutter/material.dart';

import '../../customers/models/customer_model.dart';
import '../../customers/services/customer_payment_service.dart';
import '../../customers/services/customer_service.dart';

class CreditSalesDashboardScreen
    extends StatefulWidget {
  const CreditSalesDashboardScreen({
    super.key,
  });

  @override
  State<CreditSalesDashboardScreen>
      createState() =>
          _CreditSalesDashboardScreenState();
}

class _CreditSalesDashboardScreenState
    extends State<CreditSalesDashboardScreen> {
  bool isLoading = true;

  List<CustomerModel> customers = [];

  double totalCreditSales = 0;
  double totalOutstanding = 0;
  double totalCollected = 0;

  int overdueCustomers = 0;
  int highRiskCustomers = 0;
  int blockedCustomers = 0;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    final customerData =
        await CustomerService.getCustomers();

    final collected =
        await CustomerPaymentService
            .getTotalCollected();

    double creditSales = 0;
    double outstanding = 0;

    int overdue = 0;
    int highRisk = 0;
    int blocked = 0;

    for (final customer
        in customerData) {
      creditSales +=
          customer.totalCredit;

      outstanding +=
          customer.outstandingBalance;

      if (customer.overdueDays >
          0) {
        overdue++;
      }

      if (customer.isHighRisk) {
        highRisk++;
      }

      if (customer.isBlocked) {
        blocked++;
      }
    }

    if (!mounted) return;

    setState(() {
      customers = customerData;

      totalCreditSales =
          creditSales;

      totalOutstanding =
          outstanding;

      totalCollected =
          collected;

      overdueCustomers =
          overdue;

      highRiskCustomers =
          highRisk;

      blockedCustomers =
          blocked;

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
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
            textAlign:
                TextAlign.center,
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
    final collectionRate =
        totalCreditSales <= 0
            ? 0
            : (totalCollected /
                    totalCreditSales) *
                100;

    final topDebtors =
        customers
            .where(
              (c) =>
                  c.outstandingBalance >
                  0,
            )
            .toList()
          ..sort(
            (a, b) => b
                .outstandingBalance
                .compareTo(
              a.outstandingBalance,
            ),
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Credit Sales Dashboard',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh:
                  loadDashboard,

              child: ListView(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                children: [
                  //////////////////////////////////////////////////
                  // KPI DASHBOARD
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
                        1.15,

                    children: [
                      buildMetricCard(
                        title:
                            'Credit Sales',
                        value:
                            totalCreditSales
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.point_of_sale,
                        color:
                            Colors.blue,
                      ),

                      buildMetricCard(
                        title:
                            'Outstanding',
                        value:
                            totalOutstanding
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.warning,
                        color:
                            Colors.red,
                      ),

                      buildMetricCard(
                        title:
                            'Collected',
                        value:
                            totalCollected
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.payments,
                        color:
                            Colors.green,
                      ),

                      buildMetricCard(
                        title:
                            'Collection Rate',
                        value:
                            '${collectionRate.toStringAsFixed(1)}%',
                        icon:
                            Icons.analytics,
                        color:
                            Colors.purple,
                      ),

                      buildMetricCard(
                        title:
                            'Overdue',
                        value:
                            overdueCustomers
                                .toString(),
                        icon:
                            Icons.schedule,
                        color:
                            Colors.orange,
                      ),

                      buildMetricCard(
                        title:
                            'High Risk',
                        value:
                            highRiskCustomers
                                .toString(),
                        icon:
                            Icons.shield,
                        color:
                            Colors.deepOrange,
                      ),

                      buildMetricCard(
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

                      buildMetricCard(
                        title:
                            'Customers',
                        value:
                            customers.length
                                .toString(),
                        icon:
                            Icons.people,
                        color:
                            Colors.teal,
                      ),
                    ],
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
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  if (topDebtors
                      .isEmpty)
                    const Card(
                      child: Padding(
                        padding:
                            EdgeInsets.all(
                          24,
                        ),
                        child: Center(
                          child: Text(
                            'No outstanding debts',
                          ),
                        ),
                      ),
                    ),

                  ...topDebtors
                      .take(10)
                      .map(
                        (customer) =>
                            Card(
                          child:
                              ListTile(
                            leading:
                                CircleAvatar(
                              child: Text(
                                customer
                                    .fullName[0]
                                    .toUpperCase(),
                              ),
                            ),

                            title: Text(
                              customer
                                  .fullName,
                            ),

                            subtitle:
                                Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [
                                Text(
                                  customer
                                      .customerCode,
                                ),

                                Text(
                                  'Risk Score: ${customer.riskScore.toStringAsFixed(0)}',
                                ),
                              ],
                            ),

                            trailing:
                                Column(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .center,

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .end,

                              children: [
                                Text(
                                  customer
                                      .outstandingBalance
                                      .toStringAsFixed(
                                    2,
                                  ),
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                Text(
                                  '${customer.overdueDays} days',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
    );
  }
}