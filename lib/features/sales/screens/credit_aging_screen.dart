
import 'package:flutter/material.dart';

import '../services/credit_aging_service.dart';

class CreditAgingScreen
    extends StatefulWidget {

  const CreditAgingScreen({
    super.key,
  });

  @override
  State<CreditAgingScreen>
      createState() =>
          _CreditAgingScreenState();
}

class _CreditAgingScreenState
    extends State<
        CreditAgingScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CreditAgingService
      _service =
      CreditAgingService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  CreditAgingModel? report;

  bool loading = true;

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData()
  async {

    try {

      final result =
          await _service
              .generateReport();

      if (!mounted) {
        return;
      }

      setState(() {
        report = result;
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
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    loadData();
  }

  //////////////////////////////////////////////////
  // CARD
  //////////////////////////////////////////////////

  Widget agingCard({

    required String title,

    required double amount,

  }) {

    return Card(

      child: Padding(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Row(

          mainAxisAlignment:
              MainAxisAlignment
                  .spaceBetween,

          children: [

            Text(
              title,
            ),

            Text(
              amount
                  .toStringAsFixed(
                2,
              ),
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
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
          'Credit Aging Report',
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : report == null

              ? const Center(
                  child: Text(
                    'No data found',
                  ),
                )

              : ListView(

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),

                  children: [

                    agingCard(
                      title:
                          'Current',
                      amount:
                          report!
                              .current,
                    ),

                    agingCard(
                      title:
                          '1 - 30 Days',
                      amount:
                          report!
                              .days1To30,
                    ),

                    agingCard(
                      title:
                          '31 - 60 Days',
                      amount:
                          report!
                              .days31To60,
                    ),

                    agingCard(
                      title:
                          '61 - 90 Days',
                      amount:
                          report!
                              .days61To90,
                    ),

                    agingCard(
                      title:
                          '90+ Days',
                      amount:
                          report!
                              .days90Plus,
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    Card(

                      child: Padding(

                        padding:
                            const EdgeInsets.all(
                          20,
                        ),

                        child: Column(

                          children: [

                            const Text(
                              'TOTAL OUTSTANDING',
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Text(
                              report!
                                  .total
                                  .toStringAsFixed(
                                    2,
                                  ),
                              style:
                                  const TextStyle(
                                fontSize:
                                    24,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

