
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/customer_model.dart';
import '../models/customer_payment_model.dart';
import '../services/customer_payment_service.dart';
import '../services/customer_service.dart';


import '../../../shared/utils/currency_helper.dart';

import '../../sales/services/credit_payment_allocation_service.dart';

class CustomerPaymentScreen extends StatefulWidget {
  final CustomerModel customer;

  const CustomerPaymentScreen({
    super.key,
    required this.customer,
  });

  @override
  State<CustomerPaymentScreen> createState() =>
      _CustomerPaymentScreenState();
}

class _CustomerPaymentScreenState
    extends State<CustomerPaymentScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final amountController =
      TextEditingController();

  final referenceController =
      TextEditingController();

  final notesController =
      TextEditingController();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  String paymentMethod = 'Cash';

  bool isSaving = false;

  String outstandingText = '';
  String totalCreditText = '';
  String totalPaidText = '';

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    loadCurrencyValues();
  }

  //////////////////////////////////////////////////
  // LOAD CUSTOMER FINANCIALS
  //////////////////////////////////////////////////

  Future<void> loadCurrencyValues() async {
    final customer =
        await CustomerService.getCustomerById(
      widget.customer.id,
    );

    if (customer == null) {
      return;
    }

    outstandingText =
        await CurrencyHelper.money(
      customer.outstandingBalance,
    );

    totalCreditText =
        await CurrencyHelper.money(
      customer.totalCredit,
    );

    totalPaidText =
        await CurrencyHelper.money(
      customer.totalPaid,
    );

    if (mounted) {
      setState(() {});
    }
  }

  //////////////////////////////////////////////////
  // SAVE PAYMENT
  //////////////////////////////////////////////////

  Future<void> savePayment() async {
    final amount =
        double.tryParse(
              amountController.text.trim(),
            ) ??
            0.0;

    final customer =
        await CustomerService.getCustomerById(
      widget.customer.id,
    );

    if (customer == null) {
      return;
    }

    final outstanding =
        customer.outstandingBalance;
    
    final remainingBalance =
    outstanding - amount;

    //////////////////////////////////////////////////
    // VALIDATION
    //////////////////////////////////////////////////

    if (outstanding <= 0) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Customer has no outstanding balance',
          ),
        ),
      );

      return;
    }

    if (amount <= 0) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a valid payment amount',
          ),
        ),
      );

      return;
    }

    if (amount > outstanding) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Payment exceeds outstanding balance of $outstanding',
          ),
        ),
      );

      return;
    }

  //////////////////////////////////////////////////
// CONFIRM PAYMENT
//////////////////////////////////////////////////
final paymentText =
    await CurrencyHelper.money(
  amount,
);

final remainingText =
    await CurrencyHelper.money(
  remainingBalance,
);

if (!mounted) return;

final confirmed =
    await showDialog<bool>(
  context: context,
  builder: (dialogContext) {
    return AlertDialog(
      title: const Text(
        'Confirm Payment',
      ),

      content: Column(
        mainAxisSize:
            MainAxisSize.min,
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          Text(
            'Customer: '
            '${customer.fullName}',
          ),

          const SizedBox(
            height: 12,
          ),

          Text(
  'Outstanding Balance: '
  '$outstandingText',
),

Text(
  'Payment Amount: '
  '$paymentText',
),

Container(
  width: double.infinity,
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: Colors.green.shade50,
    borderRadius: BorderRadius.circular(10),
    border: Border.all(
      color: Colors.green,
    ),
  ),
  child: Text(
    'Remaining Balance: $remainingText',
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: Colors.green,
    ),
  ),
),

        

          const SizedBox(
            height: 12,
          ),

          if (remainingBalance == 0)
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(10),
              decoration:
                  BoxDecoration(
                color:
                    Colors.orange.shade100,
                borderRadius:
                    BorderRadius.circular(
                  8,
                ),
              ),
              child: const Text(
                '⚠ This payment will fully settle the debt.',
                style: TextStyle(
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
        ],
      ),

      actions: [

        TextButton(
          onPressed: () {
            Navigator.pop(
              dialogContext,
              false,
            );
          },
          child: const Text(
            'Edit Amount',
          ),
        ),

        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              dialogContext,
              true,
            );
          },
          child: const Text(
            'Confirm',
          ),
        ),
      ],
    );
  },
);

if (confirmed != true) {
  return;
}  

    //////////////////////////////////////////////////
    // LOADING
    //////////////////////////////////////////////////

    setState(() {
      isSaving = true;
    });

    try {
      final payment =
          CustomerPaymentModel(
        id: const Uuid().v4(),
        customerId: widget.customer.id,
        customerName:
            widget.customer.fullName,
        amount: amount,
        paymentMethod:
            paymentMethod,
        reference:
            referenceController.text.trim(),
        notes:
            notesController.text.trim(),
        paymentDate:
            DateTime.now(),
      );

      //////////////////////////////////////////////////
      // SAVE PAYMENT
      //////////////////////////////////////////////////

      await CustomerPaymentService
          .recordPayment(
        payment,
      );

      //////////////////////////////////////////////////
      // APPLY TO CREDIT INVOICES
      //////////////////////////////////////////////////

      await CreditPaymentAllocationService
          .applyPayment(
        customerPhone:
            widget.customer.phoneNumber,
        amount: amount,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Payment recorded successfully',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Error: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // SUMMARY CARD
  //////////////////////////////////////////////////

  Widget buildSummaryTile({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    amountController.dispose();
    referenceController.dispose();
    notesController.dispose();
    super.dispose();
  }

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    final customer =
        widget.customer;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Collect Payment',
        ),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    child: Text(
                      customer
                          .fullName[0]
                          .toUpperCase(),
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Text(
                    customer.fullName,
                    style:
                        const TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  Text(
                    customer.customerCode,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          buildSummaryTile(
            title:
                'Outstanding Balance',
            value: outstandingText,
            icon: Icons.warning,
          ),

          buildSummaryTile(
            title: 'Total Credit',
            value: totalCreditText,
            icon:
                Icons.account_balance_wallet,
          ),

          buildSummaryTile(
            title: 'Total Paid',
            value: totalPaidText,
            icon: Icons.payments,
          ),

          const SizedBox(height: 20),

          TextField(
            controller:
                amountController,
            keyboardType:
                TextInputType.number,
            decoration:
                const InputDecoration(
              labelText: 'Amount',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue:
                paymentMethod,
            decoration:
                const InputDecoration(
              labelText:
                  'Payment Method',
              border:
                  OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Cash',
                child: Text('Cash'),
              ),
              DropdownMenuItem(
                value: 'Bank',
                child: Text(
                  'Bank Transfer',
                ),
              ),
              DropdownMenuItem(
                value:
                    'Mobile Money',
                child: Text(
                  'Mobile Money',
                ),
              ),
              DropdownMenuItem(
                value: 'Cheque',
                child: Text(
                  'Cheque',
                ),
              ),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }

              setState(() {
                paymentMethod = value;
              });
            },
          ),

          const SizedBox(height: 12),

         if (paymentMethod != 'Cash') ...[
  TextField(
    controller: referenceController,
    decoration: const InputDecoration(
      labelText: 'Reference Number',
      border: OutlineInputBorder(),
    ),
  ),
  const SizedBox(height: 12),
],

          const SizedBox(height: 12),

          TextField(
  controller: notesController,
  minLines: 2,
  maxLines: 3,
  decoration: const InputDecoration(
    labelText: 'Notes (Optional)',
    hintText: 'e.g. Paid via M-Pesa',
    border: OutlineInputBorder(),
  ),
),

          const SizedBox(height: 24),

          SizedBox(
            height: 55,
            child:
                ElevatedButton.icon(
              onPressed:
                  isSaving
                      ? null
                      : savePayment,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.save,
                    ),
              label: Text(
                isSaving
                    ? 'Saving...'
                    : 'Record Payment',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

