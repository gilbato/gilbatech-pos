import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/customer_payment_model.dart';
import '../services/customer_payment_service.dart';

class CustomerPaymentHistoryScreen
    extends StatefulWidget {
  const CustomerPaymentHistoryScreen({
    super.key,
  });

  @override
  State<CustomerPaymentHistoryScreen>
      createState() =>
          _CustomerPaymentHistoryScreenState();
}

class _CustomerPaymentHistoryScreenState
    extends State<CustomerPaymentHistoryScreen> {
  final searchController =
      TextEditingController();

  bool isLoading = true;

  List<CustomerPaymentModel>
      payments = [];

  double totalCollected = 0;

  @override
  void initState() {
    super.initState();
    loadPayments();
  }

  Future<void> loadPayments() async {
    final data =
        await CustomerPaymentService
            .getAllPayments();

    final total =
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
      totalCollected = total;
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
            size: 30,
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
    final query =
        searchController.text
            .trim()
            .toLowerCase();

    final filteredPayments =
        payments.where(
      (payment) {
        return payment.customerName
                .toLowerCase()
                .contains(query) ||
            payment.reference
                .toLowerCase()
                .contains(query) ||
            payment.paymentMethod
                .toLowerCase()
                .contains(query);
      },
    ).toList();

    final today =
        DateTime.now();

    final todayTotal =
        payments
            .where(
              (payment) =>
                  payment
                          .paymentDate
                          .year ==
                      today.year &&
                  payment
                          .paymentDate
                          .month ==
                      today.month &&
                  payment
                          .paymentDate
                          .day ==
                      today.day,
            )
            .fold<double>(
          0,
          (
            total,
            payment,
          ) =>
              total +
              payment.amount,
        );

    final averagePayment =
        payments.isEmpty
            ? 0
            : totalCollected /
                payments.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Payment History',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh:
                  loadPayments,

              child: Column(
                children: [
                  //////////////////////////////////////////////////
                  // SEARCH
                  //////////////////////////////////////////////////

                  Padding(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    child: TextField(
                      controller:
                          searchController,

                      onChanged: (_) {
                        setState(() {});
                      },

                      decoration:
                          InputDecoration(
                        hintText:
                            'Search payments...',
                        prefixIcon:
                            const Icon(
                          Icons.search,
                        ),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),
                      ),
                    ),
                  ),

                  //////////////////////////////////////////////////
                  // DASHBOARD
                  //////////////////////////////////////////////////

                  Padding(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),

                    child:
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
                              'Payments',
                          value:
                              payments.length
                                  .toString(),
                          icon:
                              Icons.receipt_long,
                          color:
                              Colors.blue,
                        ),

                        buildMetricCard(
                          title:
                              'Collected',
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
                              'Average',
                          value:
                              averagePayment
                                  .toStringAsFixed(
                            2,
                          ),
                          icon:
                              Icons.analytics,
                          color:
                              Colors.orange,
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
                              Colors.purple,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  //////////////////////////////////////////////////
                  // PAYMENT LIST
                  //////////////////////////////////////////////////

                  Expanded(
                    child:
                        filteredPayments
                                .isEmpty
                            ? const Center(
                                child: Text(
                                  'No payments found',
                                ),
                              )
                            : ListView.builder(
                                itemCount:
                                    filteredPayments
                                        .length,

                                itemBuilder:
                                    (
                                  context,
                                  index,
                                ) {
                                  final payment =
                                      filteredPayments[
                                          index];

                                  return Card(
                                    margin:
                                        const EdgeInsets.symmetric(
                                      horizontal:
                                          16,
                                      vertical:
                                          6,
                                    ),

                                    child:
                                        ListTile(
                                      leading:
                                          const CircleAvatar(
                                        child:
                                            Icon(
                                          Icons
                                              .payments,
                                        ),
                                      ),

                                      title:
                                          Text(
                                        payment
                                            .customerName,
                                      ),

                                      subtitle:
                                          Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,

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
                                          Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,

                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,

                                        children: [
                                          Text(
                                            payment
                                                .amount
                                                .toStringAsFixed(
                                              2,
                                            ),

                                            style:
                                                const TextStyle(
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),

                                          const SizedBox(
                                            height:
                                                4,
                                          ),

                                          PopupMenuButton<
                                              String>(
                                            onSelected:
                                                (
                                              value,
                                            ) {
                                              switch (
                                                  value) {
                                                case 'receipt':
                                                  break;

                                                case 'share':
                                                  break;

                                                case 'delete':
                                                  break;
                                              }
                                            },

                                            itemBuilder:
                                                (
                                              context,
                                            ) =>
                                                    const [
                                              PopupMenuItem(
                                                value:
                                                    'receipt',
                                                child:
                                                    Text(
                                                  'View Receipt',
                                                ),
                                              ),
                                              PopupMenuItem(
                                                value:
                                                    'share',
                                                child:
                                                    Text(
                                                  'Share Receipt',
                                                ),
                                              ),
                                              PopupMenuItem(
                                                value:
                                                    'delete',
                                                child:
                                                    Text(
                                                  'Delete',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
    );
  }
}