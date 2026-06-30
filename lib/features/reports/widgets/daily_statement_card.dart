import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

class DailyStatementCard
extends StatelessWidget {
final double sales;
final double profit;
final double tax;
final double refunds;
final double discounts;

const DailyStatementCard({
super.key,
required this.sales,
required this.profit,
required this.tax,
required this.refunds,
required this.discounts,
});

@override
Widget build(
BuildContext context,
) {
return Card(
elevation: 0,
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(
20,
),
),
child: Padding(
padding:
const EdgeInsets.all(
20,
),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
const Text(
'Daily Business Statement',
style: TextStyle(
fontSize: 22,
fontWeight:
FontWeight.bold,
),
),


        const SizedBox(
          height: 20,
        ),

        _row(
          'Sales',
          sales,
        ),

        _row(
          'Profit',
          profit,
        ),

        _row(
          'Tax',
          tax,
        ),

        _row(
          'Discounts',
          discounts,
        ),

        _row(
          'Refunds',
          refunds,
        ),
      ],
    ),
  ),
);


}

Widget _row(
String title,
double value,
) {
return Padding(
padding:
const EdgeInsets.symmetric(
vertical: 10,
),
child: Row(
mainAxisAlignment:
MainAxisAlignment
.spaceBetween,
children: [
Text(
title,
style:
const TextStyle(
fontSize: 16,
fontWeight:
FontWeight.w500,
),
),


      FutureBuilder<String>(
        future:
            CurrencyHelper.money(
          value,
        ),
        builder: (
          context,
          snapshot,
        ) {
          return Text(
            snapshot.data ??
                'Loading...',
            style:
                const TextStyle(
              fontSize: 16,
              fontWeight:
                  FontWeight.w600,
            ),
          );
        },
      ),
    ],
  ),
);


}
}
