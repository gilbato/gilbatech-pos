import 'package:flutter/material.dart';

import '../dialogs/smart_budget_create_account_dialog.dart';
import '../models/smart_budget_account_model.dart';
import '../services/smart_budget_account_service.dart';

class SmartBudgetAccountsScreen
    extends StatefulWidget {
  const SmartBudgetAccountsScreen({
    super.key,
  });

  @override
  State<SmartBudgetAccountsScreen>
      createState() =>
          _SmartBudgetAccountsScreenState();
}

class _SmartBudgetAccountsScreenState
    extends State<
        SmartBudgetAccountsScreen> {
  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = true;

  List<SmartBudgetAccountModel>
      accounts = [];

  int totalAccounts = 0;

  int activeAccounts = 0;

  double totalBalances = 0;

  double totalDeposits = 0;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadData();
  }

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData() async {
    setState(() {
      loading = true;
    });

    accounts =
        await SmartBudgetAccountService
            .getAccounts();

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

  //////////////////////////////////////////////////
  // CREATE ACCOUNT
  //////////////////////////////////////////////////

  Future<void> createAccount() async {
    final result =
        await showDialog<bool>(
      context: context,
      builder: (_) =>
          const SmartBudgetCreateAccountDialog(),
    );

    if (result == true) {
      await loadData();
    }
  }

  //////////////////////////////////////////////////
  // DASHBOARD CARD
  //////////////////////////////////////////////////

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            12,
          ),

          border: Border.all(
            color:
                Colors.grey.shade300,
          ),
        ),

        child: Column(
          children: [
            Icon(icon),

            const SizedBox(
              height: 8,
            ),

            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 4,
            ),

            Text(title),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Budget Accounts',
        ),

        actions: [
          IconButton(
            onPressed: loadData,
            icon:
                const Icon(Icons.refresh),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: createAccount,

        icon:
            const Icon(Icons.add),

        label: const Text(
          'Create Account',
        ),
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : Padding(
              padding:
                  const EdgeInsets.all(
                16,
              ),

              child: Column(
                children: [
                  //////////////////////////////////////////////////
                  // DASHBOARD
                  //////////////////////////////////////////////////

                  Row(
                    children: [
                      statCard(
                        title:
                            'Accounts',
                        value:
                            '$totalAccounts',
                        icon:
                            Icons.people,
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      statCard(
                        title:
                            'Active',
                        value:
                            '$activeAccounts',
                        icon:
                            Icons.check_circle,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Row(
                    children: [
                      statCard(
                        title:
                            'Balances',
                        value:
                            totalBalances
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.account_balance_wallet,
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      statCard(
                        title:
                            'Deposits',
                        value:
                            totalDeposits
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.savings,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  //////////////////////////////////////////////////
                  // LIST
                  //////////////////////////////////////////////////

                  Expanded(
                    child:
                        accounts.isEmpty
                            ? const Center(
                                child: Text(
                                  'No Smart Budget Accounts',
                                ),
                              )
                            : ListView.builder(
                                itemCount:
                                    accounts
                                        .length,

                                itemBuilder:
                                    (
                                      context,
                                      index,
                                    ) {
                                  final account =
                                      accounts[
                                          index];

                                  return Card(
                                    child:
                                        ListTile(
                                      leading:
                                          const CircleAvatar(
                                        child:
                                            Icon(
                                          Icons
                                              .account_balance_wallet,
                                        ),
                                      ),

                                      title:
                                          Text(
                                        account
                                            .customerName,
                                      ),

                                      subtitle:
                                          Text(
                                        '${account.accountType}\n'
                                        'Balance: ${account.balance.toStringAsFixed(2)}',
                                      ),

                                      trailing:
                                          Icon(
                                        account
                                                .isActive
                                            ? Icons
                                                .check_circle
                                            : Icons
                                                .block,
                                        color: account
                                                .isActive
                                            ? Colors
                                                .green
                                            : Colors
                                                .red,
                                      ),

                                      isThreeLine:
                                          true,
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
    );
  }
}