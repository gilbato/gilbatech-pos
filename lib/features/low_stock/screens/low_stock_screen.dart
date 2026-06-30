import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/low_stock_alert_model.dart';

//////////////////////////////////////////////////
// SERVICE
//////////////////////////////////////////////////

import '../services/low_stock_service.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import '../widgets/low_stock_card.dart';

class LowStockScreen
    extends StatefulWidget {
  const LowStockScreen({
    super.key,
  });

  @override
  State<LowStockScreen>
      createState() =>
          _LowStockScreenState();
}

class _LowStockScreenState
    extends State<LowStockScreen> {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<LowStockAlertModel>
      alerts = [];

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool isLoading = true;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadAlerts();
  }

  //////////////////////////////////////////////////
  // LOAD ALERTS
  //////////////////////////////////////////////////

  Future<void>
      loadAlerts() async {
    try {
      //////////////////////////////////////////////////
      // LOADING
      //////////////////////////////////////////////////

      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      //////////////////////////////////////////////////
      // ALERTS
      //////////////////////////////////////////////////

      final loadedAlerts =
          await LowStockService
              .getAlerts();

      //////////////////////////////////////////////////
      // UPDATE
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

      setState(() {
        alerts =
            loadedAlerts;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Low stock load error: $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });
    }
  }

  //////////////////////////////////////////////////
  // CRITICAL COUNT
  //////////////////////////////////////////////////

  int get criticalCount {
    return alerts
        .where(
          (e) => e.isCritical,
        )
        .length;
  }

  //////////////////////////////////////////////////
  // OPEN PRODUCT
  //////////////////////////////////////////////////

  Future<void>
      openProduct(
    LowStockAlertModel alert,
  ) async {
    //////////////////////////////////////////////////
    // TODO
    //////////////////////////////////////////////////

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        behavior:
            SnackBarBehavior
                .floating,

        content: Text(
          'Open product: ${alert.productName}',
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(
        0xFFF5F6FA,
      ),

      //////////////////////////////////////////////////
      // APP BAR
      //////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,

        centerTitle: true,

        title: const Text(
          'Low Stock Alerts',
        ),
      ),

      //////////////////////////////////////////////////
      // BODY
      //////////////////////////////////////////////////

      body:
          isLoading
              ? const Center(
                child:
                    CircularProgressIndicator(),
              )
              : RefreshIndicator(
                onRefresh:
                    loadAlerts,

                child:
                    alerts.isEmpty
                        ? ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),

                          children: [
                            SizedBox(
                              height:
                                  MediaQuery.of(
                                    context,
                                  ).size.height *
                                  0.25,
                            ),

                            //////////////////////////////////////////////////
                            // EMPTY
                            //////////////////////////////////////////////////

                            const Icon(
                              Icons
                                  .inventory_2_outlined,

                              size: 90,

                              color:
                                  Colors.grey,
                            ),

                            const SizedBox(
                              height: 20,
                            ),

                            //////////////////////////////////////////////////
                            // TITLE
                            //////////////////////////////////////////////////

                            const Center(
                              child: Text(
                                'No Low Stock Alerts',

                                style:
                                    TextStyle(
                                  fontSize:
                                      22,

                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            //////////////////////////////////////////////////
                            // SUBTITLE
                            //////////////////////////////////////////////////

                            Center(
                              child: Text(
                                'All products are sufficiently stocked',

                                textAlign:
                                    TextAlign.center,

                                style:
                                    TextStyle(
                                  color:
                                      Colors.grey
                                          .shade600,

                                  fontSize:
                                      15,
                                ),
                              ),
                            ),
                          ],
                        )
                        : RefreshIndicator(
                          onRefresh:
                              loadAlerts,

                          child:
                              ListView(
                            physics:
                                const BouncingScrollPhysics(),

                            padding:
                                const EdgeInsets.all(
                              18,
                            ),

                            children: [
                              //////////////////////////////////////////////////
                              // SUMMARY CARD
                              //////////////////////////////////////////////////

                              Container(
                                padding:
                                    const EdgeInsets.all(
                                  22,
                                ),

                                decoration:
                                    BoxDecoration(
                                  color:
                                      Colors.white,

                                  borderRadius:
                                      BorderRadius.circular(
                                    28,
                                  ),

                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors
                                          .black
                                          .withValues(alpha:
                                        0.04,
                                      ),

                                      blurRadius:
                                          12,

                                      offset:
                                          const Offset(
                                        0,
                                        5,
                                      ),
                                    ),
                                  ],
                                ),

                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [
                                    //////////////////////////////////////////////////
                                    // TITLE
                                    //////////////////////////////////////////////////

                                    const Text(
                                      'Inventory Alerts',

                                      style:
                                          TextStyle(
                                        fontSize:
                                            22,

                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 18,
                                    ),

                                    //////////////////////////////////////////////////
                                    // COUNTS
                                    //////////////////////////////////////////////////

                                    Row(
                                      children: [
                                        //////////////////////////////////////////////////
                                        // TOTAL
                                        //////////////////////////////////////////////////

                                        Expanded(
                                          child:
                                              buildSummaryBox(
                                            title:
                                                'Total Alerts',

                                            value:
                                                alerts.length
                                                    .toString(),

                                            color:
                                                Colors.orange,
                                          ),
                                        ),

                                        const SizedBox(
                                          width: 16,
                                        ),

                                        //////////////////////////////////////////////////
                                        // CRITICAL
                                        //////////////////////////////////////////////////

                                        Expanded(
                                          child:
                                              buildSummaryBox(
                                            title:
                                                'Critical',

                                            value:
                                                criticalCount
                                                    .toString(),

                                            color:
                                                Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(
                                height: 24,
                              ),

                              //////////////////////////////////////////////////
                              // ALERTS
                              //////////////////////////////////////////////////

                              ...alerts.map(
                                (alert) {
                                  return LowStockCard(
                                    alert:
                                        alert,

                                    onTap:
                                        () =>
                                            openProduct(
                                      alert,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
              ),
    );
  }

  //////////////////////////////////////////////////
  // SUMMARY BOX
  //////////////////////////////////////////////////

  Widget buildSummaryBox({
    required String title,

    required String value,

    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(
        18,
      ),

      decoration: BoxDecoration(
        color:
            color.withValues(alpha:
          0.08,
        ),

        borderRadius:
            BorderRadius.circular(
          22,
        ),
      ),

      child: Column(
        children: [
          //////////////////////////////////////////////////
          // VALUE
          //////////////////////////////////////////////////

          Text(
            value,

            style: TextStyle(
              color: color,

              fontSize: 28,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          Text(
            title,

            textAlign:
                TextAlign.center,

            style: TextStyle(
              color:
                  Colors.grey
                      .shade700,

              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}