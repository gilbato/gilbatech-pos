import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

class FinancialPositionCard
    extends StatelessWidget {
  final double cash;
  final double mobile;
  final double bank;
  final double card;
  final double credit;

  const FinancialPositionCard({
    super.key,
    required this.cash,
    required this.mobile,
    required this.bank,
    required this.card,
    required this.credit,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final total =
        cash +
        mobile +
        bank +
        card +
        credit;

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
              'Financial Position',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              'Total Financial Position',
              style: TextStyle(
                color: Colors
                    .grey.shade600,
              ),
            ),

            const SizedBox(
              height: 4,
            ),

            FutureBuilder<String>(
  future: CurrencyHelper.money(
    total,
  ),
  builder: (
    context,
    snapshot,
  ) {
    return Text(
      snapshot.data ?? '0.00',
      style: const TextStyle(
        fontSize: 24,
        fontWeight:
            FontWeight.bold,
      ),
    );
  },
),

            const SizedBox(
              height: 24,
            ),

            _buildRow(
              title: 'Cash',
              value: cash,
              total: total,
              color:
                  Colors.green,
            ),

            _buildRow(
              title:
                  'Mobile Money',
              value: mobile,
              total: total,
              color:
                  Colors.orange,
            ),

            _buildRow(
              title: 'Bank',
              value: bank,
              total: total,
              color:
                  Colors.blue,
            ),

            _buildRow(
              title: 'Card',
              value: card,
              total: total,
              color:
                  Colors.purple,
            ),

            _buildRow(
              title: 'Credit',
              value: credit,
              total: total,
              color:
                  Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow({
    required String title,
    required double value,
    required double total,
    required Color color,
  }) {
    final percent =
        total > 0
            ? value / total
            : 0.0;

    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 18,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              Text(
                '${(percent * 100).toStringAsFixed(1)}%',
                style:
                    TextStyle(
                  color: color,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 4,
          ),

          FutureBuilder<String>(
  future: CurrencyHelper.money(
    value,
  ),
  builder: (
    context,
    snapshot,
  ) {
    return Text(
      snapshot.data ?? '0.00',
      style: TextStyle(
        color:
            Colors.grey.shade700,
        fontSize: 13,
      ),
    );
  },
),
          const SizedBox(
            height: 8,
          ),

          ClipRRect(
            borderRadius:
                BorderRadius.circular(
              10,
            ),
            child:
                LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              backgroundColor:
                  Colors.grey
                      .shade200,
              valueColor:
                  AlwaysStoppedAnimation(
                color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}