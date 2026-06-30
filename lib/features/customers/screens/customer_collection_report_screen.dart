import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/customer_payment_model.dart';
import '../services/customer_payment_service.dart';

class CustomerCollectionReportScreen
    extends StatefulWidget {
  const CustomerCollectionReportScreen({
    super.key,
  });

  @override
  State<CustomerCollectionReportScreen>
      createState() =>
          _CustomerCollectionReportScreenState();
}

class _CustomerCollectionReportScreenState
    extends State<CustomerCollectionReportScreen> {
  bool isLoading = true;

  List<CustomerPaymentModel>
      payments = [];

  double totalCollected = 0;

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    final data =
        await CustomerPaymentService
            .getAllPayments();

    final collected =
        await CustomerPaymentService
            .getTotalCollected();

    data.sort(
      (a, b) => b.paymentDate
          .compareTo(
        a.paymentDate,
      ),
    );

    if (!mounted) return;

    setState(() {
      payments = data;
      totalCollected =
          collected;
      isLoading = false;
    });
  }

  Widget buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),

        borderRadius:
            BorderRadius.circular(
          16,
        ),

        border: Border.all(
          color: color.withValues(
            alpha: 0.15,
          ),
        ),
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          Icon(
            icon,
            color: color,
            size: 32,
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(
            title,
            textAlign:
                TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final today =
        DateTime.now();

    final todayCollections =
        payments.where(
      (payment) {
        return payment
                    .paymentDate.year ==
                today.year &&
            payment
                    .paymentDate.month ==
                today.month &&
            payment
                    .paymentDate.day ==
                today.day;
      },
    );

    final todayTotal =
        todayCollections.fold<double>(
      0,
      (sum, payment) =>
          sum + payment.amount,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Collection Report',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh:
                  loadReport,

              child: ListView(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                children: [
                  //////////////////////////////////////////////////
                  // KPI
                  //////////////////////////////////////////////////

                  GridView.count(
                    shrinkWrap: true,

                    physics:
                        const NeverScrollableScrollPhysics(),

                    crossAxisCount: 2,

                    crossAxisSpacing:
                        12,

                    mainAxisSpacing:
                        12,

                    childAspectRatio:
                        1.2,

                    children: [
                      buildMetricCard(
                        title:
                            'Total Collected',
                        value:
                            totalCollected
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.payments,
                        color:
                            Colors.green,
                      ),

                      buildMetricCard(
                        title:
                            'Today',
                        value:
                            todayTotal
                                .toStringAsFixed(
                          2,
                        ),
                        icon:
                            Icons.today,
                        color:
                            Colors.blue,
                      ),

                      buildMetricCard(
                        title:
                            'Transactions',
                        value:
                            payments.length
                                .toString(),
                        icon:
                            Icons.receipt_long,
                        color:
                            Colors.orange,
                      ),

                      buildMetricCard(
                        title:
                            'Customers Paid',
                        value:
                            payments
                                .map(
                                  (e) =>
                                      e.customerId,
                                )
                                .toSet()
                                .length
                                .toString(),
                        icon:
                            Icons.people,
                        color:
                            Colors.purple,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  //////////////////////////////////////////////////
                  // RECENT PAYMENTS
                  //////////////////////////////////////////////////

                  const Text(
                    'Recent Collections',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  if (payments.isEmpty)
                    const Card(
                      child: Padding(
                        padding:
                            EdgeInsets.all(
                          24,
                        ),
                        child: Center(
                          child: Text(
                            'No collections found',
                          ),
                        ),
                      ),
                    ),

                  ...payments.map(
                    (payment) =>
                        Card(
                      child: ListTile(
                        leading:
                            const CircleAvatar(
                          child: Icon(
                            Icons.payments,
                          ),
                        ),

                        title: Text(
                          payment
                              .customerName,
                        ),

                        subtitle: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [
                            Text(
                              payment
                                  .paymentMethod,
                            ),

                            Text(
                              payment
                                  .reference,
                            ),

                            Text(
                              DateFormat(
                                'dd MMM yyyy HH:mm',
                              ).format(
                                payment
                                    .paymentDate,
                              ),
                            ),
                          ],
                        ),

                        trailing:
                            Text(
                          payment.amount
                              .toStringAsFixed(
                            2,
                          ),
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}