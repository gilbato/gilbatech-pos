
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/credit_payment_model.dart';
import '../services/credit_payment_service.dart';

class PaymentHistoryScreen
    extends StatefulWidget {

  final String customerPhone;

  const PaymentHistoryScreen({

    super.key,

    required this.customerPhone,
  });

  @override
  State<PaymentHistoryScreen>
      createState() =>
          _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState
    extends State<
        PaymentHistoryScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CreditPaymentService
      _paymentService =
      CreditPaymentService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = true;

  List<CreditPaymentModel>
      payments = [];

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData()
  async {

    try {

      payments =
          await _paymentService
              .getCustomerPayments(
        widget.customerPhone,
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
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    loadData();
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
          'Payment History',
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : payments.isEmpty

              ? const Center(
                  child: Text(
                    'No payments found',
                  ),
                )

              : ListView.builder(

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),

                  itemCount:
                      payments.length,

                  itemBuilder:
                      (
                    context,
                    index,
                  ) {

                    final payment =
                        payments[index];

                    return Card(

                      margin:
                          const EdgeInsets.only(
                        bottom: 12,
                      ),

                      child: Padding(

                        padding:
                            const EdgeInsets.all(
                          16,
                        ),

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            //////////////////////////////////////////////////
                            // AMOUNT
                            //////////////////////////////////////////////////

                            Text(

                              payment.amount
                                  .toStringAsFixed(
                                2,
                              ),

                              style:
                                  const TextStyle(
                                fontSize:
                                    18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            //////////////////////////////////////////////////
                            // METHOD
                            //////////////////////////////////////////////////

                            Text(
                              'Method: '
                              '${payment.paymentMethod}',
                            ),

                            //////////////////////////////////////////////////
                            // REFERENCE
                            //////////////////////////////////////////////////

                            if (payment
                                .reference
                                .isNotEmpty)

                              Text(
                                'Reference: '
                                '${payment.reference}',
                              ),

                            //////////////////////////////////////////////////
                            // CASHIER
                            //////////////////////////////////////////////////

                            if (payment
                                .cashierName
                                .isNotEmpty)

                              Text(
                                'Cashier: '
                                '${payment.cashierName}',
                              ),

                            //////////////////////////////////////////////////
                            // DATE
                            //////////////////////////////////////////////////

                            Text(
                              DateFormat(
                                'dd MMM yyyy HH:mm',
                              ).format(
                                payment
                                    .createdAt,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

