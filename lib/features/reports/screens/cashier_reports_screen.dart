import 'package:flutter/material.dart';

import '../services/cashier_report_service.dart';

import '../widgets/report_card.dart';

class CashierReportsScreen
    extends StatefulWidget {

  const CashierReportsScreen({
    super.key,
  });

  @override
  State<CashierReportsScreen>
      createState() =>
          _CashierReportsScreenState();
}

class _CashierReportsScreenState
    extends State<CashierReportsScreen> {

  bool loading=true;

  Map<String,dynamic>
  report={};

  @override
  void initState(){

    super.initState();

    load();
  }

  Future<void>
      load() async {

    report=

    await CashierReportService
        .generateReport(
        'currentUser'
    );

    if(!mounted)return;

    setState(() {

      loading=false;
    });
  }

  @override
  Widget build(
      BuildContext context){

    return Scaffold(

      appBar:AppBar(

        title:
        const Text(
            'Cashier Report'),
      ),

      body:

      loading

          ? const Center(

        child:
        CircularProgressIndicator(),
      )

          : Padding(

        padding:
        const EdgeInsets.all(
            16),

        child:
        Column(

          children:[

            ReportCard(

              title:
              'Transactions',

              value:
              report[
              'transactions'
              ]
                  .toString(),

              icon:
              Icons.receipt,
            ),

            const SizedBox(
                height:12),

            ReportCard(

              title:
              'Revenue',

              value:
              report[
              'revenue'
              ]
                  .toString(),

              icon:
              Icons.payments,
            ),
          ],
        ),
      ),
    );
  }
}