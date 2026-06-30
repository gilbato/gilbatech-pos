import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../constants/smart_budget_account_types.dart';
import '../models/smart_budget_account_model.dart';
import '../services/smart_budget_account_service.dart';
import '../services/smart_budget_number_service.dart';

class SmartBudgetCreateAccountDialog
    extends StatefulWidget {
  const SmartBudgetCreateAccountDialog({
    super.key,
  });

  @override
  State<SmartBudgetCreateAccountDialog>
      createState() =>
          _SmartBudgetCreateAccountDialogState();
}

class _SmartBudgetCreateAccountDialogState
    extends State<
        SmartBudgetCreateAccountDialog> {
  //////////////////////////////////////////////////
  // FORM
  //////////////////////////////////////////////////

  final formKey =
      GlobalKey<FormState>();

  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final customerNameController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final depositController =
      TextEditingController();

  final dailyLimitController =
      TextEditingController();

  final monthlyLimitController =
      TextEditingController();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool saving = false;

  String selectedType =
      SmartBudgetAccountTypes.family;

  //////////////////////////////////////////////////
  // SAVE
  //////////////////////////////////////////////////

  Future<void> createAccount() async {
    if (!formKey.currentState!
        .validate()) {
      return;
    }

    try {
      setState(() {
        saving = true;
      });

      final deposit =
          double.tryParse(
                depositController.text,
              ) ??
              0;

      final dailyLimit =
          double.tryParse(
                dailyLimitController.text,
              ) ??
              0;

      final monthlyLimit =
          double.tryParse(
                monthlyLimitController.text,
              ) ??
              0;

      final account =
          SmartBudgetAccountModel(
        id: const Uuid().v4(),

        accountNumber:
            SmartBudgetNumberService
                .accountNumber(),

        customerId: '',

        customerName:
    customerNameController.text
        .trim(),

customerPhone:
    phoneController.text.trim(),

purpose:
    'Family Shopping Budget',

accountType:
    selectedType,

isActive: true,

        balance: deposit,

        totalDeposited:
            deposit,

        totalSpent: 0,

        dailyLimit:
            dailyLimit,

        monthlyLimit:
            monthlyLimit,

        todaySpent: 0,

        currentMonthSpent: 0,

        cardNumber:
            SmartBudgetNumberService
                .cardNumber(),

        qrCode:
            SmartBudgetNumberService
                .qrCode(),

        createdAt:
            DateTime.now(),
      );

      await SmartBudgetAccountService
          .createAccount(
        account,
      );

      if (!mounted) return;

      Navigator.pop(
        context,
        true,
      );
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    customerNameController.dispose();
    phoneController.dispose();
    depositController.dispose();
    dailyLimitController.dispose();
    monthlyLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return AlertDialog(
      title: const Text(
        'Create Smart Budget Account',
      ),

      content: SizedBox(
        width: 500,

        child: Form(
          key: formKey,

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,

              children: [
                //////////////////////////////////////////////////
                // CUSTOMER NAME
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      customerNameController,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Customer Name',
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.isEmpty) {
                      return 'Required';
                    }

                    return null;
                  },
                ),

                const SizedBox(
                  height: 12,
                ),

                //////////////////////////////////////////////////
                // PHONE
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      phoneController,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Phone Number',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                //////////////////////////////////////////////////
                // ACCOUNT TYPE
                //////////////////////////////////////////////////

                DropdownButtonFormField<
                    String>(
                  initialValue: selectedType,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Account Type',
                  ),

                  items:
                      SmartBudgetAccountTypes
                          .values
                          .map(
                            (type) =>
                                DropdownMenuItem(
                              value: type,
                              child:
                                  Text(type),
                            ),
                          )
                          .toList(),

                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      selectedType =
                          value;
                    });
                  },
                ),

                const SizedBox(
                  height: 12,
                ),

                //////////////////////////////////////////////////
                // DEPOSIT
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      depositController,

                  keyboardType:
                      TextInputType.number,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Initial Deposit',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                //////////////////////////////////////////////////
                // DAILY LIMIT
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      dailyLimitController,

                  keyboardType:
                      TextInputType.number,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Daily Limit',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                //////////////////////////////////////////////////
                // MONTHLY LIMIT
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      monthlyLimitController,

                  keyboardType:
                      TextInputType.number,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Monthly Limit',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: saving
              ? null
              : () {
                  Navigator.pop(
                    context,
                  );
                },
          child:
              const Text(
            'Cancel',
          ),
        ),

        ElevatedButton(
          onPressed:
              saving
                  ? null
                  : createAccount,

          child:
              saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                          CircularProgressIndicator(),
                    )
                  : const Text(
                      'Create Account',
                    ),
        ),
      ],
    );
  }
}