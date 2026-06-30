import 'package:flutter/material.dart';

import '../services/smart_budget_account_service.dart';
import 'smart_budget_accounts_screen.dart';

class SmartBudgetDashboardScreen extends StatefulWidget {
  const SmartBudgetDashboardScreen({
    super.key,
  });

  @override
  State<SmartBudgetDashboardScreen>
      createState() =>
          _SmartBudgetDashboardScreenState();
}

class _SmartBudgetDashboardScreenState
    extends State<SmartBudgetDashboardScreen> {
  bool loading = true;

  int totalAccounts = 0;
  int activeAccounts = 0;

  double totalBalances = 0;
  double totalDeposits = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
    });

    totalAccounts =
        await SmartBudgetAccountService
            .getAccountCount();

    activeAccounts =
        await SmartBudgetAccountService
            .getActiveAccountCount();

    totalBalances =
        await SmartBudgetAccountService
            .getTotalBalances();

    totalDeposits =
        await SmartBudgetAccountService
            .getTotalDeposits();

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  Widget dashboardCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 140,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius:
              BorderRadius.circular(20),
          border: Border.all(
            color:
                color.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(title),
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
          'Smart Budget Dashboard',
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView(
                padding:
                    const EdgeInsets.all(
                  16,
                ),
                children: [
                  Row(
                    children: [
                      dashboardCard(
                        title: 'Accounts',
                        value:
                            '$totalAccounts',
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      dashboardCard(
                        title: 'Active',
                        value:
                            '$activeAccounts',
                        icon: Icons.check,
                        color: Colors.green,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Row(
                    children: [
                      dashboardCard(
                        title: 'Balances',
                        value:
                            totalBalances
                                .toStringAsFixed(
                          2,
                        ),
                        icon: Icons
                            .account_balance_wallet,
                        color:
                            Colors.orange,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      dashboardCard(
                        title: 'Deposits',
                        value:
                            totalDeposits
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.savings,
                        color:
                            Colors.deepPurple,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  GridView.count(
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.5,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const SmartBudgetAccountsScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.account_balance_wallet,
                        ),
                        label: const Text(
                          'Accounts',
                        ),
                      ),

                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.analytics,
                        ),
                        label: const Text(
                          'Reports',
                        ),
                      ),

                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.savings,
                        ),
                        label: const Text(
                          'Deposits',
                        ),
                      ),

                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.history,
                        ),
                        label: const Text(
                          'History',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}