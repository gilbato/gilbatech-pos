
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/customer_credit_summary_model.dart';
import '../services/credit_customer_service.dart';

class CustomerCreditProfileScreen
    extends StatefulWidget {

  const CustomerCreditProfileScreen({
    super.key,
  });

  @override
  State<CustomerCreditProfileScreen>
      createState() =>
          _CustomerCreditProfileScreenState();
}

class _CustomerCreditProfileScreenState
    extends State<
        CustomerCreditProfileScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CreditCustomerService
      _creditService =
      CreditCustomerService();

  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      phoneController =
      TextEditingController();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  CustomerCreditSummaryModel?
      summary;

  bool loading = false;

  //////////////////////////////////////////////////
  // SEARCH
  //////////////////////////////////////////////////

  Future<void> search() async {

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
          await _creditService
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
  // RISK COLOR
  //////////////////////////////////////////////////

  Color riskColor(
    String risk,
  ) {

    switch (risk) {

      case 'HIGH':
        return Colors.red;

      case 'MEDIUM':
        return Colors.orange;

      default:
        return Colors.green;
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
          'Customer Credit Profile',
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
                  onPressed: search,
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

            if (
                summary != null)

              Expanded(

                child: ListView(

                  children: [

                    //////////////////////////////////////////////////
                    // PROFILE CARD
                    //////////////////////////////////////////////////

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
                                fontSize:
                                    20,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            Text(
                              summary!
                                  .customerPhone,
                            ),

                            const SizedBox(
                              height: 12,
                            ),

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
                                    riskColor(
                                      summary!
                                          .riskLevel,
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
                                'Risk: ${summary!.riskLevel}',
                                style:
                                    TextStyle(
                                  color:
                                      riskColor(
                                    summary!
                                        .riskLevel,
                                  ),
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 16,
                            ),

                            Text(
                              'Outstanding Balance',
                            ),

                            Text(
                              summary!
                                  .outstandingBalance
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
                              height: 12,
                            ),

                            Text(
                              'Active Loans: ${summary!.activeLoans}',
                            ),

                            Text(
                              'Overdue Loans: ${summary!.overdueLoans}',
                            ),

                            if (summary!
                                    .lastCreditDate !=
                                null)

                              Text(
                                'Last Credit: '
                                '${DateFormat('dd MMM yyyy').format(summary!.lastCreditDate!)}',
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    //////////////////////////////////////////////////
                    // ACTIONS
                    //////////////////////////////////////////////////

                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.receipt_long,
                      ),
                      label: const Text(
                        'Print Statement',
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.history,
                      ),
                      label: const Text(
                        'View Credit History',
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.payments,
                      ),
                      label: const Text(
                        'Credit Payments',
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

