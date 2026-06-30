import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

import '../models/refund_analytics_model.dart';

class RefundAnalyticsCard extends StatelessWidget {
final RefundAnalyticsModel analytics;

const RefundAnalyticsCard({
super.key,
required this.analytics,
});

@override
Widget build(BuildContext context) {


return Card(
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius:
        BorderRadius.circular(20),
  ),
  child: Padding(
    padding:
        const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        const Text(
          'Refund Intelligence',
          style: TextStyle(
            fontSize: 18,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(
          height: 20,
        ),

        //////////////////////////////////////////////////
        // REFUND AMOUNT
        //////////////////////////////////////////////////

        FutureBuilder<String>(
          future:
              CurrencyHelper.money(
            analytics.refundAmount,
          ),
          builder:
              (context, snapshot) {

            return _metric(
              'Refund Amount',
              snapshot.data ?? '...',
            );
          },
        ),

        //////////////////////////////////////////////////
        // REFUND COUNT
        //////////////////////////////////////////////////

        _metric(
          'Refund Count',
          analytics.refundCount
              .toString(),
        ),

        //////////////////////////////////////////////////
        // REFUND RATE
        //////////////////////////////////////////////////

        _metric(
          'Refund Rate',
          '${analytics.refundRate.toStringAsFixed(1)}%',
        ),

        const Divider(),

        //////////////////////////////////////////////////
        // TOP REASON
        //////////////////////////////////////////////////

        _metric(
          'Top Reason',
          analytics.topReason,
        ),

        //////////////////////////////////////////////////
        // TOP PRODUCT
        //////////////////////////////////////////////////

        _metric(
          'Top Product',
          analytics.topProduct,
        ),
      ],
    ),
  ),
);


}

//////////////////////////////////////////////////
// METRIC ROW
//////////////////////////////////////////////////

Widget _metric(
String label,
String value,
) {


return Padding(
  padding:
      const EdgeInsets.symmetric(
    vertical: 6,
  ),
  child: Row(
    mainAxisAlignment:
        MainAxisAlignment
            .spaceBetween,
    children: [

      Expanded(
        child: Text(label),
      ),

      Expanded(
        child: Text(
          value,
          textAlign:
              TextAlign.right,
          style:
              const TextStyle(
            fontWeight:
                FontWeight.w600,
          ),
        ),
      ),
    ],
  ),
);


}
}
