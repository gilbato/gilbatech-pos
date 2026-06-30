import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/customer_service.dart';

class CustomerAgingReportScreen
    extends StatefulWidget {
  const CustomerAgingReportScreen({
    super.key,
  });

  @override
  State<CustomerAgingReportScreen>
      createState() =>
          _CustomerAgingReportScreenState();
}

class _CustomerAgingReportScreenState
    extends State<CustomerAgingReportScreen> {
  bool isLoading = true;

  List<CustomerModel> customers = [];

  double currentDebt = 0;
  double debt30 = 0;
  double debt60 = 0;
  double debt90 = 0;
  double debt90Plus = 0;

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    final data =
        await CustomerService.getCustomers();

    double current = 0;
    double d30 = 0;
    double d60 = 0;
    double d90 = 0;
    double d90PlusLocal = 0;

    for (final customer in data) {
      final balance =
          customer.outstandingBalance;

      if (balance <= 0) {
        continue;
      }

      final overdueDays =
          customer.overdueDays;

      if (overdueDays <= 0) {
        current += balance;
      } else if (overdueDays <= 30) {
        d30 += balance;
      } else if (overdueDays <= 60) {
        d60 += balance;
      } else if (overdueDays <= 90) {
        d90 += balance;
      } else {
        d90PlusLocal += balance;
      }
    }

    if (!mounted) return;

    setState(() {
      customers = data;

      currentDebt = current;
      debt30 = d30;
      debt60 = d60;
      debt90 = d90;
      debt90Plus = d90PlusLocal;

      isLoading = false;
    });
  }

  Widget buildMetricCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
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
            color: color,
            size: 30,
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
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

  Color bucketColor(
    int overdueDays,
  ) {
    if (overdueDays <= 0) {
      return Colors.green;
    }

    if (overdueDays <= 30) {
      return Colors.blue;
    }

    if (overdueDays <= 60) {
      return Colors.orange;
    }

    if (overdueDays <= 90) {
      return Colors.deepOrange;
    }

    return Colors.red;
  }

  String bucketLabel(
    int overdueDays,
  ) {
    if (overdueDays <= 0) {
      return 'Current';
    }

    if (overdueDays <= 30) {
      return '1-30 Days';
    }

    if (overdueDays <= 60) {
      return '31-60 Days';
    }

    if (overdueDays <= 90) {
      return '61-90 Days';
    }

    return '90+ Days';
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final totalDebt =
        currentDebt +
        debt30 +
        debt60 +
        debt90 +
        debt90Plus;

    final debtCustomers = customers
        .where(
          (c) =>
              c.outstandingBalance > 0,
        )
        .toList();

    debtCustomers.sort(
      (a, b) =>
          b.overdueDays.compareTo(
        a.overdueDays,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Customer Aging Report',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh:
                  loadReport,

              child: ListView(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                children: [
                  //////////////////////////////////////////////////
                  // SUMMARY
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
                        1.2,

                    children: [
                      buildMetricCard(
                        title:
                            'Total Debt',
                        value:
                            totalDebt
                                .toStringAsFixed(
                          2,
                        ),
                        color:
                            Colors.purple,
                        icon:
                            Icons.account_balance_wallet,
                      ),

                      buildMetricCard(
                        title:
                            'Current',
                        value:
                            currentDebt
                                .toStringAsFixed(
                          2,
                        ),
                        color:
                            Colors.green,
                        icon:
                            Icons.check_circle,
                      ),

                      buildMetricCard(
                        title:
                            '1-30 Days',
                        value:
                            debt30
                                .toStringAsFixed(
                          2,
                        ),
                        color:
                            Colors.blue,
                        icon:
                            Icons.schedule,
                      ),

                      buildMetricCard(
                        title:
                            '31-60 Days',
                        value:
                            debt60
                                .toStringAsFixed(
                          2,
                        ),
                        color:
                            Colors.orange,
                        icon:
                            Icons.warning,
                      ),

                      buildMetricCard(
                        title:
                            '61-90 Days',
                        value:
                            debt90
                                .toStringAsFixed(
                          2,
                        ),
                        color:
                            Colors.deepOrange,
                        icon:
                            Icons.error,
                      ),

                      buildMetricCard(
                        title:
                            '90+ Days',
                        value:
                            debt90Plus
                                .toStringAsFixed(
                          2,
                        ),
                        color:
                            Colors.red,
                        icon:
                            Icons.block,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  //////////////////////////////////////////////////
                  // CUSTOMER AGING LIST
                  //////////////////////////////////////////////////

                  const Text(
                    'Aging Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  if (debtCustomers
                      .isEmpty)
                    const Card(
                      child: Padding(
                        padding:
                            EdgeInsets.all(
                          24,
                        ),
                        child: Center(
                          child: Text(
                            'No outstanding debts found',
                          ),
                        ),
                      ),
                    ),

                  ...debtCustomers.map(
                    (customer) =>
                        Card(
                      child: ListTile(
                        leading:
                            CircleAvatar(
                          backgroundColor:
                              bucketColor(
                            customer
                                .overdueDays,
                          ),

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

                        subtitle: Text(
                          bucketLabel(
                            customer
                                .overdueDays,
                          ),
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