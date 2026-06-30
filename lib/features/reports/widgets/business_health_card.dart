import 'package:flutter/material.dart';

class BusinessHealthCard extends StatelessWidget {
  final double profitability;
  final double inventory;
  final double collections;
  final double operations;

  const BusinessHealthCard({
    super.key,
    required this.profitability,
    required this.inventory,
    required this.collections,
    required this.operations,
  });

  @override
  Widget build(BuildContext context) {
    final overall =
        (profitability +
                inventory +
                collections +
                operations) /
            4;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(
          20,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Business Health',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            _metric(
              'Profitability',
              profitability,
              Colors.green,
            ),

            _metric(
              'Inventory',
              inventory,
              Colors.teal,
            ),

            _metric(
              'Collections',
              collections,
              Colors.orange,
            ),

            _metric(
              'Operations',
              operations,
              Colors.blue,
            ),

            const Divider(
              height: 30,
            ),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                const Text(
                  'Overall Score',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                Text(
                  '${overall.toStringAsFixed(0)}%',
                  style:
                      const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(
    String title,
    double value,
    Color color,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 16,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [
              Text(title),
              Text(
                '${value.toStringAsFixed(0)}%',
              ),
            ],
          ),
          const SizedBox(
            height: 6,
          ),
          LinearProgressIndicator(
            value: value / 100,
            color: color,
          ),
        ],
      ),
    );
  }
}