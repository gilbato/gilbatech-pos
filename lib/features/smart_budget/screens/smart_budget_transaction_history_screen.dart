import 'package:flutter/material.dart';

import '../models/smart_budget_transaction_model.dart';
import '../services/smart_budget_transaction_service.dart';

class SmartBudgetTransactionHistoryScreen
    extends StatefulWidget {

  final String accountId;
  final String customerName;

  const SmartBudgetTransactionHistoryScreen({
    super.key,
    required this.accountId,
    required this.customerName,
  });

  @override
  State<
      SmartBudgetTransactionHistoryScreen>
      createState() =>
          _SmartBudgetTransactionHistoryScreenState();
}

class _SmartBudgetTransactionHistoryScreenState
    extends State<
        SmartBudgetTransactionHistoryScreen> {

  bool loading = true;

  List<SmartBudgetTransactionModel>
      transactions = [];

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void>
      loadTransactions() async {

    transactions =
        await SmartBudgetTransactionService
            .getByAccount(
      widget.accountId,
    );

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.customerName} Transactions',
        ),
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : transactions.isEmpty
              ? const Center(
                  child: Text(
                    'No Transactions',
                  ),
                )
              : ListView.builder(
                  itemCount:
                      transactions.length,
                  itemBuilder:
                      (context, index) {

                    final transaction =
                        transactions[index];

                    return Card(
                      margin:
                          const EdgeInsets.all(
                        8,
                      ),

                      child: ListTile(
                        leading:
                            const CircleAvatar(
                          child:
                              Icon(
                            Icons.receipt,
                          ),
                        ),

                        title: Text(
                          transaction
                              .transactionType,
                        ),

                        subtitle: Text(
                          'Amount: '
                          '${transaction.amount.toStringAsFixed(2)}',
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}