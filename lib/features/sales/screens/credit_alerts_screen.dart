
import 'package:flutter/material.dart';

import '../models/credit_alert_model.dart';
import '../services/credit_alert_service.dart';

class CreditAlertsScreen
    extends StatefulWidget {

  const CreditAlertsScreen({
    super.key,
  });

  @override
  State<CreditAlertsScreen>
      createState() =>
          _CreditAlertsScreenState();
}

class _CreditAlertsScreenState
    extends State<
        CreditAlertsScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CreditAlertService
      _service =
      CreditAlertService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = true;

  List<CreditAlertModel>
      alerts = [];

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData()
  async {

    try {

      final result =
          await _service
              .getAlerts();

      if (!mounted) {
        return;
      }

      setState(() {
        alerts = result;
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
  // ICON
  //////////////////////////////////////////////////

  IconData alertIcon(
    String type,
  ) {

    switch (type) {

      case 'BLACKLIST':
        return Icons.block;

      case 'OVERDUE':
        return Icons.warning;

      case 'HIGH_RISK':
        return Icons.dangerous;

      case 'HIGH_DEBT':
        return Icons.account_balance;

      default:
        return Icons.notifications;
    }
  }

  //////////////////////////////////////////////////
  // COLOR
  //////////////////////////////////////////////////

  Color alertColor(
    String type,
  ) {

    switch (type) {

      case 'BLACKLIST':
        return Colors.red;

      case 'OVERDUE':
        return Colors.orange;

      case 'HIGH_RISK':
        return Colors.deepOrange;

      case 'HIGH_DEBT':
        return Colors.purple;

      default:
        return Colors.blue;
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
          'Credit Alerts',
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : alerts.isEmpty

              ? const Center(
                  child: Text(
                    'No credit alerts found',
                  ),
                )

              : RefreshIndicator(

                  onRefresh:
                      loadData,

                  child: ListView.builder(

                    padding:
                        const EdgeInsets.all(
                      12,
                    ),

                    itemCount:
                        alerts.length,

                    itemBuilder:
                        (
                      context,
                      index,
                    ) {

                      final alert =
                          alerts[index];

                      return Card(

                        margin:
                            const EdgeInsets.only(
                          bottom: 10,
                        ),

                        child: ListTile(

                          leading: CircleAvatar(

                            backgroundColor:
                                alertColor(
                              alert.alertType,
                            ),

                            child: Icon(
                              alertIcon(
                                alert.alertType,
                              ),
                              color:
                                  Colors.white,
                            ),
                          ),

                          title: Text(
                            alert.customerName,
                          ),

                          subtitle:
                              Column(

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              Text(
                                alert.customerPhone,
                              ),

                              const SizedBox(
                                height: 4,
                              ),

                              Text(
                                alert.message,
                              ),

                              const SizedBox(
                                height: 4,
                              ),

                              Text(
                                alert.alertType,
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
                    },
                  ),
                ),
    );
  }
}

