
import 'package:flutter/material.dart';

import '../models/customer_credit_summary_model.dart';
import '../services/credit_customer_service.dart';
import '../services/credit_payment_service.dart';
import '../models/credit_payment_model.dart';

class CreditPaymentScreen
    extends StatefulWidget {

  const CreditPaymentScreen({
    super.key,
  });

  @override
  State<CreditPaymentScreen>
      createState() =>
          _CreditPaymentScreenState();
}

class _CreditPaymentScreenState
    extends State<
        CreditPaymentScreen> {

  //////////////////////////////////////////////////
  // SERVICES
  //////////////////////////////////////////////////

  final CreditCustomerService
      _customerService =
      CreditCustomerService();

  final CreditPaymentService
      _paymentService =
      CreditPaymentService();

  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      phoneController =
      TextEditingController();

  final TextEditingController
      amountController =
      TextEditingController();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  CustomerCreditSummaryModel?
      summary;

  bool loading = false;

  String paymentMethod =
      'Cash';

  //////////////////////////////////////////////////
  // SEARCH CUSTOMER
  //////////////////////////////////////////////////

  Future<void>
      searchCustomer() async {

    final phone =
        phoneController.text.trim();

    if (phone.isEmpty) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final result =
          await _customerService
              .getSummary(
        phone,
      );

      setState(() {
        summary = result;
      });

    } finally {

      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }


//////////////////////////////////////////////////
// APPLY PAYMENT
//////////////////////////////////////////////////

Future<void> applyPayment() async {

  if (summary == null) {
    return;
  }

  final amount =
      double.tryParse(
            amountController.text
                .replaceAll(
              ',',
              '',
            )
                .trim(),
          ) ??
          0;

  if (amount <= 0) {

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      const SnackBar(
        content: Text(
          'Invalid payment amount',
        ),
      ),
    );

    return;
  }

  setState(() {
    loading = true;
  });

  try {

    //////////////////////////////////////////////////
    // PAYMENT RECORD
    //////////////////////////////////////////////////

    final payment =
        CreditPaymentModel(

      id:
          DateTime.now()
              .millisecondsSinceEpoch
              .toString(),

      customerPhone:
          summary!.customerPhone,

      customerName:
          summary!.customerName,

      amount:
          amount,

      paymentMethod:
          paymentMethod,

      reference: '',

      cashierId: '',

      cashierName: '',

      createdAt:
          DateTime.now(),
    );

    //////////////////////////////////////////////////
    // APPLY PAYMENT
    //////////////////////////////////////////////////

    final overPayment =
        await _paymentService
            .applyPayment(
      payment: payment,
    );

    //////////////////////////////////////////////////
    // REFRESH CUSTOMER
    //////////////////////////////////////////////////

    await searchCustomer();

    amountController.clear();

    if (!mounted) {
      return;
    }

    //////////////////////////////////////////////////
    // SUCCESS
    //////////////////////////////////////////////////

    String message =
        'Payment applied successfully';

    if (overPayment > 0) {

      message =
          'Payment applied. Overpayment: '
          '${overPayment.toStringAsFixed(2)}';
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
      ),
    );

  } catch (e) {

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          'Payment failed: $e',
        ),
      ),
    );

  } finally {

    if (mounted) {

      setState(() {
        loading = false;
      });
    }
  }
}



  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Credit Payments',
        ),
      ),

      body: Padding(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(

          children: [

            //////////////////////////////////////////////////
            // SEARCH
            //////////////////////////////////////////////////

            Row(

              children: [

                Expanded(
                  child: TextField(
                    controller:
                        phoneController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Customer Phone',
                    ),
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                ElevatedButton(
                  onPressed:
                      searchCustomer,
                  child:
                      const Text(
                    'Search',
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),

            if (loading)
              const CircularProgressIndicator(),

            //////////////////////////////////////////////////
            // SUMMARY
            //////////////////////////////////////////////////

            if (summary != null)

              Card(

                child: Padding(

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        summary!
                            .customerName,
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      Text(
                        summary!
                            .customerPhone,
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Text(
                        'Outstanding: '
                        '${summary!.outstandingBalance}',
                      ),

                      Text(
                        'Active Loans: '
                        '${summary!.activeLoans}',
                      ),

                      Text(
                        'Overdue Loans: '
                        '${summary!.overdueLoans}',
                      ),

                      Text(
                        'Risk Level: '
                        '${summary!.riskLevel}',
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // PAYMENT
            //////////////////////////////////////////////////

            TextField(
              controller:
                  amountController,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText:
                    'Payment Amount',
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            DropdownButtonFormField<
                String>(

              initialValue:
                  paymentMethod,

              items: const [

                DropdownMenuItem(
                  value: 'Cash',
                  child: Text(
                    'Cash',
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
                  value: 'Bank',
                  child: Text(
                    'Bank',
                  ),
                ),

                DropdownMenuItem(
                  value: 'Card',
                  child: Text(
                    'Card',
                  ),
                ),
              ],

              onChanged:
                  (value) {

                if (value == null) {
                  return;
                }

                setState(() {
                  paymentMethod =
                      value;
                });
              },
            ),

            const SizedBox(
              height: 20,
            ),

            ElevatedButton.icon(

              onPressed:
                  applyPayment,

              icon: const Icon(
                Icons.payment,
              ),

              label: const Text(
                'Apply Payment',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

