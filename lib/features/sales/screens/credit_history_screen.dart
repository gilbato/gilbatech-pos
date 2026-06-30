
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/sale_model.dart';
import '../services/credit_customer_service.dart';

class CreditHistoryScreen
    extends StatefulWidget {

  final String customerPhone;

  const CreditHistoryScreen({
    super.key,
    required this.customerPhone,
  });

  @override
  State<CreditHistoryScreen>
      createState() =>
          _CreditHistoryScreenState();
}

class _CreditHistoryScreenState
    extends State<
        CreditHistoryScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CreditCustomerService
      _creditService =
      CreditCustomerService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = true;

  List<SaleModel> sales = [];

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData() async {

    setState(() {
      loading = true;
    });

    try {

      final result =
          await _creditService
              .getCustomerCredits(
        widget.customerPhone,
      );

      result.sort(
        (a, b) =>
            b.createdAt.compareTo(
          a.createdAt,
        ),
      );

      sales = result;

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
  // STATUS COLOR
  //////////////////////////////////////////////////

  Color statusColor(
    SaleModel sale,
  ) {

    if (sale.balance <= 0) {
      return Colors.green;
    }

    if (sale.isOverdue) {
      return Colors.red;
    }

    return Colors.orange;
  }

  String statusText(
    SaleModel sale,
  ) {

    if (sale.balance <= 0) {
      return 'PAID';
    }

    if (sale.isOverdue) {
      return 'OVERDUE';
    }

    return 'ACTIVE';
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
          'Credit History',
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : sales.isEmpty

              ? const Center(
                  child: Text(
                    'No credit history found',
                  ),
                )

              : ListView.builder(

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),

                  itemCount:
                      sales.length,

                  itemBuilder:
                      (
                    context,
                    index,
                  ) {

                    final sale =
                        sales[index];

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
                            // RECEIPT
                            //////////////////////////////////////////////////

                            Text(
                              sale.receiptNumber,
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            //////////////////////////////////////////////////
                            // DATE
                            //////////////////////////////////////////////////

                            Text(
                              DateFormat(
                                'dd MMM yyyy HH:mm',
                              ).format(
                                sale.createdAt,
                              ),
                            ),

                            const SizedBox(
                              height: 12,
                            ),

                            //////////////////////////////////////////////////
                            // AMOUNTS
                            //////////////////////////////////////////////////

                            Text(
                              'Total: ${sale.total}',
                            ),

                            Text(
                              'Paid: ${sale.amountPaid.toStringAsFixed(2)}',
                            ),

                            Text(
                              'Balance: ${sale.balance.toStringAsFixed(2)}',
                            ),

                            const SizedBox(
                              height: 12,
                            ),

                            //////////////////////////////////////////////////
                            // DUE DATE
                            //////////////////////////////////////////////////

                            if (sale.dueDate !=
                                null)

                              Text(
                                'Due Date: '
                                '${DateFormat('dd MMM yyyy').format(sale.dueDate!)}',
                              ),

                            const SizedBox(
                              height: 10,
                            ),

                            //////////////////////////////////////////////////
                            // STATUS
                            //////////////////////////////////////////////////

                            Container(

                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal:
                                    12,
                                vertical:
                                    6,
                              ),

                              decoration:
                                  BoxDecoration(

                                color:
                                    statusColor(
                                      sale,
                                    ).withValues(
                                  alpha:
                                      0.15,
                                ),

                                borderRadius:
                                    BorderRadius.circular(
                                  8,
                                ),
                              ),

                              child: Text(

                                statusText(
                                  sale,
                                ),

                                style:
                                    TextStyle(
                                  color:
                                      statusColor(
                                    sale,
                                  ),
                                  fontWeight:
                                      FontWeight.bold,
                                ),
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

