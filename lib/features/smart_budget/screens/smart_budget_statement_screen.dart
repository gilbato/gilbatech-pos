import 'package:flutter/material.dart';

import '../models/smart_budget_account_model.dart';
import '../models/smart_budget_transaction_model.dart';

import '../services/smart_budget_transaction_service.dart';

import '../../../shared/utils/currency_helper.dart';

class SmartBudgetStatementScreen
    extends StatefulWidget {
  final SmartBudgetAccountModel account;

  const SmartBudgetStatementScreen({
    super.key,
    required this.account,
  });

  @override
  State<SmartBudgetStatementScreen>
      createState() =>
          _SmartBudgetStatementScreenState();
}

class _SmartBudgetStatementScreenState
    extends State<
        SmartBudgetStatementScreen> {
  bool isLoading = true;

  List<SmartBudgetTransactionModel>
      transactions = [];

  String balanceText = '';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final data =
        await SmartBudgetTransactionService
            .getTransactionsByAccount(
      widget.account.id,
    );

    final balance =
        await CurrencyHelper.money(
      widget.account.balance,
    );

    if (!mounted) return;

    setState(() {
      transactions = data;
      balanceText = balance;
      isLoading = false;
    });
  }

  Future<String> formatAmount(
    double amount,
  ) async {
    return CurrencyHelper.money(
      amount,
    );
  }

  Color getAmountColor(
    String type,
  ) {
    if (type.toLowerCase().contains(
          'deposit',
        )) {
      return Colors.green;
    }

    return Colors.red;
  }

  IconData getTransactionIcon(
    String type,
  ) {
    final value =
        type.toLowerCase();

    if (value.contains(
      'deposit',
    )) {
      return Icons.arrow_downward;
    }

    if (value.contains(
      'withdraw',
    )) {
      return Icons.arrow_upward;
    }

    if (value.contains(
      'purchase',
    )) {
      return Icons.shopping_cart;
    }

    if (value.contains(
      'transfer',
    )) {
      return Icons.swap_horiz;
    }

    return Icons.receipt_long;
  }

  Widget buildTransactionCard(
    SmartBudgetTransactionModel tx,
  ) {
    return FutureBuilder<String>(
      future: formatAmount(
        tx.amount,
      ),
      builder: (
        context,
        snapshot,
      ) {
        return Card(
          elevation: 2,
          margin:
              const EdgeInsets.only(
            bottom: 10,
          ),
          child: ListTile(
            leading: CircleAvatar(
              child: Icon(
                getTransactionIcon(
                  tx.transactionType,
                ),
              ),
            ),

            title: Text(
              tx.transactionType,
            ),

            subtitle: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  tx.referenceNumber,
                ),

                Text(
                  tx.transactionDate
                      .toString(),
                ),
              ],
            ),

            trailing: Text(
              snapshot.data ?? '',
              style: TextStyle(
                color: getAmountColor(
                  tx.transactionType,
                ),
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Budget Statement',
        ),
      ),

      body: isLoading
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
                  //////////////////////////////////////////////////
                  // ACCOUNT SUMMARY
                  //////////////////////////////////////////////////

                  Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          const Text(
                            'Account Summary',
                            style:
                                TextStyle(
                              fontSize:
                                  20,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          Text(
                            'Customer: ${widget.account.customerName}',
                          ),

                          Text(
                            'Account: ${widget.account.accountNumber}',
                          ),

                          Text(
                            'Status: ${widget.account.accountStatus}',
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          Text(
                            'Balance',
                            style:
                                TextStyle(
                              color: Colors
                                  .grey[600],
                            ),
                          ),

                          Text(
                            balanceText,
                            style:
                                const TextStyle(
                              fontSize:
                                  24,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  //////////////////////////////////////////////////
                  // TRANSACTIONS
                  //////////////////////////////////////////////////

                  const Text(
                    'Transactions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  if (transactions
                      .isEmpty)
                    const Card(
                      child: Padding(
                        padding:
                            EdgeInsets.all(
                          24,
                        ),
                        child: Center(
                          child: Text(
                            'No transactions found',
                          ),
                        ),
                      ),
                    ),

                  ...transactions.map(
                    buildTransactionCard,
                  ),
                ],
              ),
            ),
    );
  }
}