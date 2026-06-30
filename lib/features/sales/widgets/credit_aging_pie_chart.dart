import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/credit_aging_service.dart';

class CreditAgingPieChart
    extends StatefulWidget {

  const CreditAgingPieChart({
    super.key,
  });

  @override
  State<CreditAgingPieChart>
      createState() =>
          _CreditAgingPieChartState();
}

class _CreditAgingPieChartState
    extends State<
        CreditAgingPieChart> {

  final CreditAgingService
      _service =
      CreditAgingService();

  CreditAgingModel?
      report;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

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

  @override
  Widget build(
    BuildContext context,
  ) {

    if (loading) {

      return const SizedBox(
        height: 250,
        child: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    if (report == null) {

      return const SizedBox(
        height: 250,
        child: Center(
          child: Text(
            'No aging data',
          ),
        ),
      );
    }

    return Card(

      child: Padding(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(

          children: [

            const Text(
              'Debt Aging Distribution',
              style: TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            SizedBox(

              height: 250,

              child: PieChart(

                PieChartData(

                  sections: [

                    PieChartSectionData(
                      value:
                          report!.current,
                      title:
                          'Current',
                      radius: 80,
                    ),

                    PieChartSectionData(
                      value:
                          report!
                              .days1To30,
                      title:
                          '1-30',
                      radius: 80,
                    ),

                    PieChartSectionData(
                      value:
                          report!
                              .days31To60,
                      title:
                          '31-60',
                      radius: 80,
                    ),

                    PieChartSectionData(
                      value:
                          report!
                              .days61To90,
                      title:
                          '61-90',
                      radius: 80,
                    ),

                    PieChartSectionData(
                      value:
                          report!
                              .days90Plus,
                      title:
                          '90+',
                      radius: 80,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}