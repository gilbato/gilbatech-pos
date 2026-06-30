
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/customer_model.dart';
import '../services/customer_service.dart';
import '../../smart_budget/models/smart_budget_account_model.dart';
import '../../smart_budget/services/smart_budget_account_service.dart';
import '../../smart_budget/services/smart_budget_card_service.dart';

class CustomerAddDialog extends StatefulWidget {
  const CustomerAddDialog({
    super.key,
  });

  @override
  State<CustomerAddDialog> createState() =>
      _CustomerAddDialogState();
}

class _CustomerAddDialogState
    extends State<CustomerAddDialog> {
  final formKey =
      GlobalKey<FormState>();

  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final nameController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final emailController =
      TextEditingController();

  final addressController =
      TextEditingController();

  final creditLimitController =
      TextEditingController();

  //////////////////////////////////////////////////
  // ACCOUNT TYPE
  //////////////////////////////////////////////////

  String accountMode = 'credit';

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool saving = false;

  //////////////////////////////////////////////////
  // SAVE CUSTOMER
  //////////////////////////////////////////////////

  Future<void> saveCustomer() async {
    if (!formKey.currentState!
        .validate()) {
      return;
    }

    setState(() {
      saving = true;
    });

    final customer =
        CustomerModel(
      id: const Uuid().v4(),

      customerCode:
          'CUS-${DateTime.now().millisecondsSinceEpoch}',

      fullName:
          nameController.text.trim(),

      phoneNumber:
          phoneController.text.trim(),

      email:
          emailController.text.trim(),

      address:
          addressController.text.trim(),

      //////////////////////////////////////////////////
      // ACCOUNT TYPE
      //////////////////////////////////////////////////

      hasCreditAccount:
          accountMode == 'credit' ||
              accountMode == 'both',

      hasSmartBudgetAccount:
          accountMode == 'budget' ||
              accountMode == 'both',

      accountMode: accountMode,

      //////////////////////////////////////////////////
      // CREDIT
      //////////////////////////////////////////////////

      creditLimit:
          double.tryParse(
                creditLimitController.text,
              ) ??
              0,

      totalCredit: 0,
      totalPaid: 0,
      outstandingBalance: 0,

      //////////////////////////////////////////////////
      // RISK
      //////////////////////////////////////////////////

      isBlocked: false,
      overdueDays: 0,
      riskScore: 0,

      //////////////////////////////////////////////////
      // AUDIT
      //////////////////////////////////////////////////

      createdAt: DateTime.now(),
    );

    await CustomerService.addCustomer(
      customer,
    );
    if (
    accountMode == 'budget' ||
    accountMode == 'both') {

  final account =
      SmartBudgetAccountModel(
    id: const Uuid().v4(),

    accountNumber:
        SmartBudgetCardService
            .generateAccountNumber(),

    customerId: customer.id,

    customerName:
        customer.fullName,

    customerPhone:
        customer.phoneNumber,

    purpose:
        'Customer Budget',

    accountType:
        'Family',

    isActive: true,

    balance: 0,

    totalDeposited: 0,

    totalSpent: 0,

    dailyLimit: 0,

    monthlyLimit: 0,

    todaySpent: 0,

    currentMonthSpent: 0,

    cardNumber:
        SmartBudgetCardService
            .generateCardNumber(),

    qrCode:
        SmartBudgetCardService
            .generateQrCode(),

    createdAt:
        DateTime.now(),
  );

  await SmartBudgetAccountService
      .createAccount(
    account,
  );
}

    if (!mounted) {
      return;
    }

    Navigator.pop(
      context,
      true,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    creditLimitController.dispose();

    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return AlertDialog(
      title: const Text(
        'Add Customer',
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
                // NAME
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      nameController,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Full Name',
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Full Name is required';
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
                // EMAIL
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      emailController,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Email',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                //////////////////////////////////////////////////
                // ADDRESS
                //////////////////////////////////////////////////

                TextFormField(
                  controller:
                      addressController,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Address',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

 //////////////////////////////////////////////////
// ACCOUNT MODE
//////////////////////////////////////////////////

DropdownButtonFormField<String>(
  isExpanded: true,
  initialValue: accountMode,

  decoration: const InputDecoration(
    labelText: 'Account Type',
    border: OutlineInputBorder(),
  ),

  items: const [
    DropdownMenuItem(
      value: 'credit',
      child: Text(
        'Credit Only',
        overflow: TextOverflow.ellipsis,
      ),
    ),
    DropdownMenuItem(
      value: 'budget',
      child: Text(
        'Smart Budget Only',
        overflow: TextOverflow.ellipsis,
      ),
    ),
    DropdownMenuItem(
      value: 'both',
      child: Text(
        'Credit + Smart Budget',
        overflow: TextOverflow.ellipsis,
      ),
    ),
  ],

  onChanged: (value) {
    if (value == null) {
      return;
    }

    setState(() {
      accountMode = value;
    });
  },
),

const SizedBox(
  height: 12,
),

                //////////////////////////////////////////////////
                // CREDIT LIMIT
                //////////////////////////////////////////////////

                if (accountMode ==
                        'credit' ||
                    accountMode ==
                        'both')
                  TextFormField(
                    controller:
                        creditLimitController,

                    keyboardType:
                        TextInputType.number,

                    decoration:
                        const InputDecoration(
                      labelText:
                          'Credit Limit',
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
              const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: saving
              ? null
              : saveCustomer,
          child: saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child:
                      CircularProgressIndicator(),
                )
              : const Text(
                  'Save',
                ),
        ),
      ],
    );
  }
}

