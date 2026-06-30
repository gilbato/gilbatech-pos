import 'package:flutter/material.dart';

import '../../customers/models/customer_model.dart';
import '../../customers/services/customer_service.dart';

class DebtRecoveryDashboardScreen
    extends StatefulWidget {
  const DebtRecoveryDashboardScreen({
    super.key,
  });

  @override
  State<DebtRecoveryDashboardScreen>
      createState() =>
          _DebtRecoveryDashboardScreenState();
}

class _DebtRecoveryDashboardScreenState
    extends State<DebtRecoveryDashboardScreen> {
  bool isLoading = true;

  List<CustomerModel> customers = [];

  double totalOverdueDebt = 0;

  int overdueAccounts = 0;
  int highRiskAccounts = 0;
  int blockedAccounts = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final data =
        await CustomerService.getCustomers();

    double overdueDebt = 0;

    int overdue = 0;
    int highRisk = 0;
    int blocked = 0;

    for (final customer in data) {
      if (customer.outstandingBalance >
          0) {
        overdueDebt +=
            customer.outstandingBalance;
      }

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
      customers = data;

      totalOverdueDebt =
          overdueDebt;

      overdueAccounts =
          overdue;

      highRiskAccounts =
          highRisk;

      blockedAccounts =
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
            textAlign:
                TextAlign.center,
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

  Color riskColor(
    CustomerModel customer,
  ) {
    if (customer.isBlocked) {
      return Colors.red;
    }

    if (customer.isHighRisk) {
      return Colors.deepOrange;
    }

    if (customer.overdueDays >
        30) {
      return Colors.orange;
    }

    return Colors.blue;
  }

  String riskLabel(
    CustomerModel customer,
  ) {
    if (customer.isBlocked) {
      return 'BLOCKED';
    }

    if (customer.isHighRisk) {
      return 'HIGH RISK';
    }

    if (customer.overdueDays >
        30) {
      return 'OVERDUE';
    }

    return 'ACTIVE';
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final recoveryQueue =
        customers
            .where(
              (customer) =>
                  customer
                          .outstandingBalance >
                      0 ||
                  customer
                          .overdueDays >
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
          'Debt Recovery Dashboard',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh:
                  loadData,

              child: ListView(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                children: [
                  //////////////////////////////////////////////////
                  // KPI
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
                            'Overdue Debt',
                        value:
                            totalOverdueDebt
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.account_balance_wallet,
                        color:
                            Colors.red,
                      ),

                      buildMetricCard(
                        title:
                            'Overdue Accounts',
                        value:
                            overdueAccounts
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
                            highRiskAccounts
                                .toString(),
                        icon:
                            Icons.warning,
                        color:
                            Colors.deepOrange,
                      ),

                      buildMetricCard(
                        title:
                            'Blocked',
                        value:
                            blockedAccounts
                                .toString(),
                        icon:
                            Icons.block,
                        color:
                            Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  //////////////////////////////////////////////////
                  // RECOVERY QUEUE
                  //////////////////////////////////////////////////

                  const Text(
                    'Recovery Queue',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  if (recoveryQueue
                      .isEmpty)
                    const Card(
                      child: Padding(
                        padding:
                            EdgeInsets.all(
                          24,
                        ),
                        child: Center(
                          child: Text(
                            'No overdue accounts',
                          ),
                        ),
                      ),
                    ),

                  ...recoveryQueue.map(
                    (customer) =>
                        Card(
                      child: ListTile(
                        leading:
                            CircleAvatar(
                          backgroundColor:
                              riskColor(
                            customer,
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

                        subtitle:
                            Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [
                            Text(
                              customer
                                  .phoneNumber,
                            ),

                            Text(
                              'Risk Score: ${customer.riskScore.toStringAsFixed(0)}',
                            ),

                            Text(
                              'Overdue: ${customer.overdueDays} days',
                            ),
                          ],
                        ),

                        trailing:
                            PopupMenuButton<
                                String>(
                          onSelected:
                              (
                            value,
                          ) async {
                            switch (
                                value) {
                              case 'call':
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text(
                                      'Call ${customer.fullName}',
                                    ),
                                  ),
                                );
                                break;

                              case 'sms':
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text(
                                      'SMS reminder for ${customer.fullName}',
                                    ),
                                  ),
                                );
                                break;

                              case 'block':
                                await CustomerService
                                    .blacklistCustomer(
                                  customer.id,
                                );

                                await loadData();

                                break;
                            }
                          },

                          itemBuilder:
                              (
                            context,
                          ) =>
                                  const [
                            PopupMenuItem(
                              value:
                                  'call',
                              child: Text(
                                'Call Customer',
                              ),
                            ),
                            PopupMenuItem(
                              value:
                                  'sms',
                              child: Text(
                                'Send Reminder',
                              ),
                            ),
                            PopupMenuItem(
                              value:
                                  'block',
                              child: Text(
                                'Blacklist Customer',
                              ),
                            ),
                          ],
                        ),

                        isThreeLine:
                            true,
                      ),
                    ),
                  ),
                ],
              ),
            ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: () {
          loadData();
        },
        icon: const Icon(
          Icons.refresh,
        ),
        label: const Text(
          'Refresh',
        ),
      ),
    );
  }
}