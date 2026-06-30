import 'package:flutter/material.dart';

import 'report_action_tile.dart';

class ExecutiveActionsGrid
extends StatelessWidget {
const ExecutiveActionsGrid({
super.key,
});

@override
Widget build(
BuildContext context,
) {
return GridView.count(
shrinkWrap: true,
physics:
const NeverScrollableScrollPhysics(),
crossAxisCount: 2,
crossAxisSpacing: 16,
mainAxisSpacing: 16,
childAspectRatio: 1.15,
children: [
//////////////////////////////////////////////////
// DAILY STATEMENT
//////////////////////////////////////////////////


    ReportActionTile(
      title:
          'Daily Statement',
      icon:
          Icons.assessment_outlined,
      onTap: () {},
    ),

    //////////////////////////////////////////////////
    // SHIFT REPORT
    //////////////////////////////////////////////////

    ReportActionTile(
      title:
          'Shift Report',
      icon:
          Icons.schedule_outlined,
      onTap: () {},
    ),

    //////////////////////////////////////////////////
    // PROFIT & LOSS
    //////////////////////////////////////////////////

    ReportActionTile(
      title:
          'Profit & Loss',
      icon:
          Icons.trending_up,
      onTap: () {},
    ),

    //////////////////////////////////////////////////
    // CREDIT REPORT
    //////////////////////////////////////////////////

    ReportActionTile(
      title:
          'Credit Report',
      icon:
          Icons.credit_score_outlined,
      onTap: () {},
    ),

    //////////////////////////////////////////////////
    // SALES REPORT
    //////////////////////////////////////////////////

    ReportActionTile(
      title:
          'Sales Report',
      icon:
          Icons.point_of_sale,
      onTap: () {},
    ),

    //////////////////////////////////////////////////
    // INVENTORY REPORT
    //////////////////////////////////////////////////

    ReportActionTile(
      title:
          'Inventory',
      icon:
          Icons.inventory_2_outlined,
      onTap: () {},
    ),

    //////////////////////////////////////////////////
    // CUSTOMER REPORT
    //////////////////////////////////////////////////

    ReportActionTile(
      title:
          'Customers',
      icon:
          Icons.people_outline,
      onTap: () {},
    ),

    //////////////////////////////////////////////////
    // EXPORT REPORTS
    //////////////////////////////////////////////////

    ReportActionTile(
      title:
          'Export Data',
      icon:
          Icons.download_outlined,
      onTap: () {},
    ),
  ],
);


}
}
