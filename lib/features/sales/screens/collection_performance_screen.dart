import 'package:flutter/material.dart';

import '../services/collection_performance_service.dart';

class CollectionPerformanceScreen
    extends StatefulWidget {

  const CollectionPerformanceScreen({
    super.key,
  });

  @override
  State<CollectionPerformanceScreen>
      createState() =>
          _CollectionPerformanceScreenState();
}

class _CollectionPerformanceScreenState
    extends State<
        CollectionPerformanceScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CollectionPerformanceService
      _service =
      CollectionPerformanceService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  CollectionPerformanceModel?
      report;

  bool loading = true;

  //////////////////////////////////////////////////
  // LOAD DATA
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
  // KPI CARD
  //////////////////////////////////////////////////

  Widget metricCard({

    required String title,

    required String value,

    required IconData icon,

  }) {

    return Card(

      elevation: 3,

      child: Padding(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(

          mainAxisSize:
              MainAxisSize.min,

          children: [

            Icon(
              icon,
              size: 32,
            ),

            const SizedBox(
              height: 12,
            ),

            Text(
              title,
              textAlign:
                  TextAlign.center,
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              value,
              style:
                  const TextStyle(
                fontSize: 18,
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
          'Collection Performance',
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
                    'No collection data found',
                  ),
                )

              : RefreshIndicator(

                  onRefresh:
                      loadData,

                  child: GridView.count(

                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    crossAxisCount: 2,

                    crossAxisSpacing:
                        12,

                    mainAxisSpacing:
                        12,

                    children: [

                      metricCard(

                        title:
                            'Today',

                        value: report!
                            .todayCollections
                            .toStringAsFixed(
                              2,
                            ),

                        icon:
                            Icons.today,
                      ),

                      metricCard(

                        title:
                            'This Week',

                        value: report!
                            .weekCollections
                            .toStringAsFixed(
                              2,
                            ),

                        icon:
                            Icons.date_range,
                      ),

                      metricCard(

                        title:
                            'This Month',

                        value: report!
                            .monthCollections
                            .toStringAsFixed(
                              2,
                            ),

                        icon:
                            Icons.calendar_month,
                      ),

                      metricCard(

                        title:
                            'Payments',

                        value: report!
                            .paymentCount
                            .toString(),

                        icon:
                            Icons.payments,
                      ),

                      metricCard(

                        title:
                            'Average Payment',

                        value: report!
                            .averagePayment
                            .toStringAsFixed(
                              2,
                            ),

                        icon:
                            Icons.analytics,
                      ),
                    ],
                  ),
                ),
    );
  }
}