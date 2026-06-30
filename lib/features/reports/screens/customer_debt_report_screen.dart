import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CUSTOMER
//////////////////////////////////////////////////

import '../../customers/services/customer_account_service.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import '../widgets/report_card.dart';

class CustomerDebtReportScreen
    extends StatefulWidget {

  const CustomerDebtReportScreen({
    super.key,
  });

  @override
  State<CustomerDebtReportScreen>
      createState() =>
          _CustomerDebtReportScreenState();
}

class _CustomerDebtReportScreenState
    extends State<
        CustomerDebtReportScreen> {

  List accounts=[];

  bool loading=true;

  double totalDebt=0;

  @override
  void initState(){

    super.initState();

    loadData();
  }

  Future<void>
      loadData() async {

    final data=
        await CustomerAccountService
            .getAccounts();

    double debt=0;

    for(
    final item
    in data
    ){

      debt +=
          item.currentDebt;
    }

    if(!mounted)return;

    setState(() {

      accounts=data;

      totalDebt=debt;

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
            'Customer Debt'),
      ),

      body:

      loading

          ? const Center(

        child:
        CircularProgressIndicator(),
      )

          : ListView(

        padding:
        const EdgeInsets.all(
            16),

        children:[

          ReportCard(

            title:
            'Total Outstanding',

            value:
            totalDebt
                .toStringAsFixed(
                2),

            icon:
            Icons.account_balance_wallet,
          ),

          const SizedBox(
              height:20),

          ...accounts.map(

                  (account){

                return Padding(

                  padding:
                  const EdgeInsets.only(
                      bottom:12),

                  child:
                  ReportCard(

                    title:
                    account.customerId,

                    value:
                    account.currentDebt
                        .toStringAsFixed(
                        2),

                    icon:
                    Icons.person,
                  ),
                );
              }
          )
        ],
      ),
    );
  }
}