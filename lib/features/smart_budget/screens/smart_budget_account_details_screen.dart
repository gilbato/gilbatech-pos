import 'package:flutter/material.dart';

import '../models/smart_budget_account_model.dart';
import '../services/smart_budget_account_service.dart';
import '../dialogs/smart_budget_deposit_dialog.dart';
import 'smart_budget_transaction_history_screen.dart';

class SmartBudgetAccountDetailsScreen
    extends StatefulWidget {

  final SmartBudgetAccountModel account;

  const SmartBudgetAccountDetailsScreen({
    super.key,
    required this.account,
  });

  @override
  State<
      SmartBudgetAccountDetailsScreen>
      createState() =>
          _SmartBudgetAccountDetailsScreenState();
}

class _SmartBudgetAccountDetailsScreenState
    extends State<
        SmartBudgetAccountDetailsScreen> {

 Future<void> depositFunds() async {

  final result =
      await showDialog<
          Map<String, dynamic>>(
    context: context,
    builder: (_) =>
        SmartBudgetDepositDialog(
      customerName:
          account.customerName,
    ),
  );

  if (result == null) {
    return;
  }

  final amount =
      (result['amount'] ?? 0)
          as double;

  if (amount <= 0) {
    return;
  }

  await SmartBudgetAccountService
      .deposit(
    accountId: account.id,
    amount: amount,
  );

  await refresh();

  if (!mounted) return;

  ScaffoldMessenger.of(context)
      .showSnackBar(
    SnackBar(
      content: Text(
        'Deposit successful: '
        '${amount.toStringAsFixed(2)}',
      ),
    ),
  );
}           

  late SmartBudgetAccountModel
      account;

  @override
  void initState() {
    super.initState();

    account = widget.account;
  }

  Future<void> refresh() async {
    final updated =
        await SmartBudgetAccountService
            .getAccount(
      account.id,
    );

    if (updated == null) {
      return;
    }

    setState(() {
      account = updated;
    });
  }

  Widget infoTile(
    String title,
    String value,
  ) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          account.customerName,
        ),
      ),

      body: ListView(
        children: [

          Card(
            margin:
                const EdgeInsets.all(
              12,
            ),

            child: Column(
              children: [

                infoTile(
                  'Account Number',
                  account.accountNumber,
                ),

                infoTile(
                  'Card Number',
                  account.cardNumber,
                ),

                infoTile(
                  'Phone',
                  account.customerPhone,
                ),

                infoTile(
                  'Account Type',
                  account.accountType,
                ),

                infoTile(
                  'Balance',
                  account.balance
                      .toStringAsFixed(
                    2,
                  ),
                ),

                infoTile(
                  'Total Deposited',
                  account.totalDeposited
                      .toStringAsFixed(
                    2,
                  ),
                ),

                infoTile(
                  'Total Spent',
                  account.totalSpent
                      .toStringAsFixed(
                    2,
                  ),
                ),

                infoTile(
                  'Daily Limit',
                  account.dailyLimit
                      .toStringAsFixed(
                    2,
                  ),
                ),

                infoTile(
                  'Monthly Limit',
                  account.monthlyLimit
                      .toStringAsFixed(
                    2,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.all(
              12,
            ),

            child: Column(
  children: [

    //////////////////////////////////////////////////
    // DEPOSIT
    //////////////////////////////////////////////////

    SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(
          Icons.add_circle,
        ),
        label: const Text(
          'Deposit Funds',
        ),
        onPressed: depositFunds,
      ),
    ),

    const SizedBox(
      height: 12,
    ),


SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    icon: const Icon(
      Icons.history,
    ),
    label: const Text(
      'Transactions',
    ),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              SmartBudgetTransactionHistoryScreen(
            accountId: account.id,
            customerName:
                account.customerName,
          ),
        ),
      );
    },
  ),
),

const SizedBox(
  height: 12,
),


    //////////////////////////////////////////////////
    // SUSPEND / ACTIVATE
    //////////////////////////////////////////////////

    SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(
          Icons.pause,
        ),
        label: Text(
          account.isActive
              ? 'Suspend Account'
              : 'Activate Account',
        ),
        onPressed: () async {

          if (account.isActive) {

            await SmartBudgetAccountService
                .suspendAccount(
              account.id,
            );

          } else {

            await SmartBudgetAccountService
                .activateAccount(
              account.id,
            );
          }

          await refresh();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}