import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

class ExecutiveSummaryCard
    extends StatelessWidget {
  final double sales;
  final double profit;
  final int transactions;

  const ExecutiveSummaryCard({
    super.key,
    required this.sales,
    required this.profit,
    required this.transactions,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final double margin =
        sales > 0
            ? (profit / sales) * 100
            : 0.0;

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(
        24,
      ),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        gradient:
            const LinearGradient(
          begin:
              Alignment.topLeft,
          end:
              Alignment
                  .bottomRight,
          colors: [
            Color(0xff0f172a),
            Color(0xff1e293b),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color:
                Colors.black26,
            blurRadius: 12,
            offset:
                Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,
        children: [
          const Text(
            "TODAY'S BUSINESS",
            style: TextStyle(
              color:
                  Colors.white70,
              fontSize: 14,
              fontWeight:
                  FontWeight.w600,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          FutureBuilder<String>(
            future:
                CurrencyHelper
                    .money(
              sales,
            ),
            builder: (
              context,
              snapshot,
            ) {
              return Text(
                snapshot.data ??
                    '0.00',
                style:
                    const TextStyle(
                  fontSize: 32,
                  fontWeight:
                      FontWeight
                          .bold,
                  color:
                      Colors.white,
                ),
              );
            },
          ),

          const SizedBox(
            height: 6,
          ),

          const Text(
            'Net Revenue Today',
            style: TextStyle(
              color:
                  Colors.white60,
            ),
          ),

         const SizedBox(
  height: 24,
),

Row(
  crossAxisAlignment:
      CrossAxisAlignment.start,
  children: [
    Expanded(
      flex: 2,
      child: _profitMetric(
        profit,
      ),
    ),

    Expanded(
      child: _metric(
        title: 'Margin',
        value:
            '${margin.toStringAsFixed(1)}%',
      ),
    ),

    Expanded(
      child: _metric(
        title: 'Orders',
        value:
            transactions.toString(),
      ),
    ),
  ],
),
        ],
      ),
    );
  }

  Widget _profitMetric(
    double profit,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment
              .start,
      children: [
        const Text(
          'Profit',
          style: TextStyle(
            color:
                Colors.white70,
            fontSize: 13,
          ),
        ),

        const SizedBox(
          height: 6,
        ),

       FutureBuilder<String>(
  future: CurrencyHelper.money(
    profit,
  ),
  builder: (
    context,
    snapshot,
  ) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment:
          Alignment.centerLeft,
      child: Text(
        snapshot.data ??
            '0.00',
        style:
            const TextStyle(
          color: Colors.white,
          fontWeight:
              FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  },
),
      ],
    );
  }

  Widget _metric({
    required String title,
    required String value,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment
              .start,
      children: [
        Text(
          title,
          style:
              const TextStyle(
            color:
                Colors.white70,
            fontSize: 13,
          ),
        ),

        const SizedBox(
          height: 6,
        ),

        Text(
          value,
          style:
              const TextStyle(
            color:
                Colors.white,
            fontWeight:
                FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}