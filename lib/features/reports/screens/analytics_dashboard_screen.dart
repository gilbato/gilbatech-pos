import 'package:flutter/material.dart';

import '../services/analytics_service.dart';
import '../models/sales_analytics_model.dart';

class AnalyticsDashboardScreen
    extends StatefulWidget {

  const AnalyticsDashboardScreen({
    super.key,
  });

  @override
  State<AnalyticsDashboardScreen>
      createState() =>
          _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState
    extends State<AnalyticsDashboardScreen> {

  SalesAnalyticsModel?
      analytics;

  bool loading=true;

  @override
  void initState(){

    super.initState();

    loadData();
  }

  Future<void>
      loadData() async {

    analytics=
        await AnalyticsService
            .getAnalytics();

    if(!mounted) return;

    setState(() {

      loading=false;

    });
  }

  Widget card({

    required String title,

    required String value,

    required IconData icon,

  }){

    return Card(

      child:Padding(

        padding:
        const EdgeInsets.all(
            16),

        child:Row(

          children:[

            Icon(
              icon,
              size:35,
            ),

            const SizedBox(
                width:15),

            Expanded(

              child:Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children:[

                  Text(title),

                  Text(

                    value,

                    style:
                    const TextStyle(

                      fontSize:20,

                      fontWeight:
                      FontWeight.bold,
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
      BuildContext context){

    return Scaffold(

      appBar:AppBar(

        title:
        const Text(
            'Analytics'),
      ),

      body:

      loading

          ? const Center(
          child:
          CircularProgressIndicator())

          : ListView(

        padding:
        const EdgeInsets.all(
            16),

        children:[

          card(

            title:
            'Total Sales',

            value:
            analytics!
                .totalSales
                .toStringAsFixed(
                2),

            icon:
            Icons.payments,
          ),

          card(

            title:
            'Profit',

            value:
            analytics!
                .totalProfit
                .toStringAsFixed(
                2),

            icon:
            Icons.trending_up,
          ),

          card(

            title:
            'Transactions',

            value:
            analytics!
                .transactions
                .toString(),

            icon:
            Icons.receipt,
          ),

          card(

            title:
            'Customers',

            value:
            analytics!
                .customers
                .toString(),

            icon:
            Icons.people,
          ),
        ],
      ),
    );
  }
}