import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/customer_credit_summary_model.dart';

class CustomerCreditSummaryWidget
    extends StatelessWidget {

  final CustomerCreditSummaryModel summary;

  final String Function(
    double amount,
  ) moneyFormatter;

  const CustomerCreditSummaryWidget({

    super.key,

    required this.summary,

    required this.moneyFormatter,

  });

  Color get riskColor {

    switch (
      summary.riskLevel
    ) {

      case 'HIGH':
        return Colors.red;

      case 'MEDIUM':
        return Colors.orange;

      default:
        return Colors.green;
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Container(

      width: double.infinity,

      padding:
          const EdgeInsets.all(
        16,
      ),

      decoration:
          BoxDecoration(

        color:
            Colors.white,

        borderRadius:
            BorderRadius.circular(
          12,
        ),

        border:
            Border.all(
          color:
              Colors.grey.shade300,
        ),
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          const Text(

            'Customer Credit Profile',

            style: TextStyle(
              fontSize: 16,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const Divider(),

          //////////////////////////////////////////////////
          // CUSTOMER
          //////////////////////////////////////////////////

          Text(
            summary.customerName,
          ),

          Text(
            summary.customerPhone,
          ),

          const SizedBox(
            height: 12,
          ),

          //////////////////////////////////////////////////
          // OUTSTANDING
          //////////////////////////////////////////////////

          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [

              const Text(
                'Outstanding',
              ),

              Text(
                moneyFormatter(
                  summary
                      .outstandingBalance,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 6,
          ),

          //////////////////////////////////////////////////
          // ACTIVE
          //////////////////////////////////////////////////

          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [

              const Text(
                'Active Loans',
              ),

              Text(
                summary.activeLoans
                    .toString(),
              ),
            ],
          ),

          const SizedBox(
            height: 6,
          ),

          //////////////////////////////////////////////////
          // OVERDUE
          //////////////////////////////////////////////////

          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [

              const Text(
                'Overdue Loans',
              ),

              Text(
                summary.overdueLoans
                    .toString(),
              ),
            ],
          ),

          const SizedBox(
            height: 12,
          ),

          //////////////////////////////////////////////////
          // RISK
          //////////////////////////////////////////////////

          Container(

            padding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),

            decoration:
                BoxDecoration(

              color:
                  riskColor
                      .withValues(
                alpha: 0.15,
              ),

              borderRadius:
                  BorderRadius.circular(
                8,
              ),
            ),

            child: Text(

              'Risk Level: ${summary.riskLevel}',

              style: TextStyle(
                color:
                    riskColor,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          //////////////////////////////////////////////////
          // LAST CREDIT
          //////////////////////////////////////////////////

          if (
              summary
                      .lastCreditDate !=
                  null)

            Padding(

              padding:
                  const EdgeInsets.only(
                top: 12,
              ),

              child: Text(
                'Last Credit: '
                '${DateFormat('dd MMM yyyy').format(summary.lastCreditDate!)}',
              ),
            ),
        ],
      ),
    );
  }
}