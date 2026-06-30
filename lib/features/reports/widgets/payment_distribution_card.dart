import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/payment_distribution_model.dart';

class PaymentDistributionCard
    extends StatelessWidget {
  final PaymentDistributionModel data;

  const PaymentDistributionCard({
    super.key,
    required this.data,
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
              'Payment Distribution',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius:
                      40,
                  sectionsSpace: 3,
                  sections: [
                    _section(
                      'Cash',
                      data.cash,
                      Colors.green,
                    ),
                    _section(
                      'Mobile',
                      data.mobileMoney,
                      Colors.orange,
                    ),
                    _section(
                      'Bank',
                      data.bank,
                      Colors.blue,
                    ),
                    _section(
                      'Card',
                      data.card,
                      Colors.purple,
                    ),
                    _section(
                      'Credit',
                      data.credit,
                      Colors.red,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            _row(
              'Cash',
              data.percentage(
                data.cash,
              ),
            ),

            _row(
              'Mobile Money',
              data.percentage(
                data.mobileMoney,
              ),
            ),

            _row(
              'Bank',
              data.percentage(
                data.bank,
              ),
            ),

            _row(
              'Card',
              data.percentage(
                data.card,
              ),
            ),

            _row(
              'Credit',
              data.percentage(
                data.credit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PieChartSectionData _section(
    String title,
    double value,
    Color color,
  ) {
    return PieChartSectionData(
      value: value,
      color: color,
      radius: 60,
      title:
          value > 0
              ? title
              : '',
    );
  }

  Widget _row(
    String label,
    double percent,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(label),
          Text(
            '${percent.toStringAsFixed(1)}%',
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}