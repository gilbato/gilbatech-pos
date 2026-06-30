import 'package:flutter/material.dart';

import '../models/credit_dashboard_metric_model.dart';
import '../services/credit_dashboard_service.dart';
import '../widgets/credit_aging_pie_chart.dart';

class CreditAnalyticsDashboardScreen
    extends StatefulWidget {

  const CreditAnalyticsDashboardScreen({
    super.key,
  });

  @override
  State<CreditAnalyticsDashboardScreen>
      createState() =>
          _CreditAnalyticsDashboardScreenState();
}

class _CreditAnalyticsDashboardScreenState
    extends State<
        CreditAnalyticsDashboardScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CreditDashboardService
      _service =
      CreditDashboardService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  CreditDashboardMetricModel?
      metrics;

  bool loading = true;

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData()
  async {

    try {

      final result =
          await _service
              .loadDashboard();

      if (!mounted) {
        return;
      }

      setState(() {
        metrics = result;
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

          mainAxisAlignment:
              MainAxisAlignment.center,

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
              textAlign:
                  TextAlign.center,
                  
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
        'Credit Analytics',
      ),
    ),

    body: loading

        ? const Center(
            child:
                CircularProgressIndicator(),
          )

        : metrics == null

            ? const Center(
                child: Text(
                  'No analytics data found',
                ),
              )

            : RefreshIndicator(

                onRefresh:
                    loadData,

                child: ListView(

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),

                  children: [

                    //////////////////////////////////////////////////
                    // KPI GRID
                    //////////////////////////////////////////////////

                    SizedBox(

                      height: 520,

                      child: GridView.count(

                        physics:
                            const NeverScrollableScrollPhysics(),

                        crossAxisCount: 2,

                        crossAxisSpacing:
                            12,

                        mainAxisSpacing:
                            12,

                        children: [

                          metricCard(
                            title:
                                'Outstanding Debt',
                            value:
                                metrics!
                                    .outstanding
                                    .toStringAsFixed(
                                      2,
                                    ),
                            icon:
                                Icons.account_balance,
                          ),

                          metricCard(
                            title:
                                'Overdue Debt',
                            value:
                                metrics!
                                    .overdue
                                    .toStringAsFixed(
                                      2,
                                    ),
                            icon:
                                Icons.warning,
                          ),

                          metricCard(
                            title:
                                'Customers With Debt',
                            value:
                                metrics!
                                    .customersWithDebt
                                    .toString(),
                            icon:
                                Icons.people,
                          ),

                          metricCard(
                            title:
                                'Active Loans',
                            value:
                                metrics!
                                    .activeLoans
                                    .toString(),
                            icon:
                                Icons.credit_score,
                          ),

                          metricCard(
                            title:
                                'Collections Today',
                            value:
                                metrics!
                                    .collectedToday
                                    .toStringAsFixed(
                                      2,
                                    ),
                            icon:
                                Icons.today,
                          ),

                          metricCard(
                            title:
                                'Collections Month',
                            value:
                                metrics!
                                    .collectedMonth
                                    .toStringAsFixed(
                                      2,
                                    ),
                            icon:
                                Icons.calendar_month,
                          ),
                        ],
                      ),
                    ),

                    //////////////////////////////////////////////////
                    // AGING CHART
                    //////////////////////////////////////////////////

                    const SizedBox(
                      height: 20,
                    ),

                    const CreditAgingPieChart(),

                    const SizedBox(
                      height: 20,
                    ),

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

                            const Text(
                              'Portfolio Summary',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 12,
                            ),

                            Text(
                              'Outstanding Debt: '
                              '${metrics!.outstanding.toStringAsFixed(2)}',
                            ),

                            Text(
                              'Overdue Debt: '
                              '${metrics!.overdue.toStringAsFixed(2)}',
                            ),

                            Text(
                              'Customers With Debt: '
                              '${metrics!.customersWithDebt}',
                            ),

                            Text(
                              'Active Loans: '
                              '${metrics!.activeLoans}',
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