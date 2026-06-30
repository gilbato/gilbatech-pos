import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';
import '../models/sales_trend_model.dart';

class SalesTrendCard extends StatelessWidget {
  final List<SalesTrendModel> trend;

  const SalesTrendCard({
    super.key,
    required this.trend,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    if (trend.isEmpty) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            20,
          ),
        ),
        child: const Padding(
          padding:
              EdgeInsets.all(
            24,
          ),
          child: Center(
            child: Text(
              'No sales trend data available',
            ),
          ),
        ),
      );
    }

    final maxSales = trend
        .map(
          (e) => e.sales,
        )
        .reduce(
          (a, b) => a > b ? a : b,
        );

    final totalSales = trend.fold(
      0.0,
      (
        total,
        item,
      ) =>
          total + item.sales,
    );

    final averageSales =
        totalSales / trend.length;

    final highestPeriod = trend
        .reduce(
          (a, b) =>
              a.sales > b.sales
                  ? a
                  : b,
        );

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
              'Sales Trend',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            Row(
              children: [
                Expanded(
                  child:
                      _summaryCard(
                    'Highest',
                    highestPeriod
                        .label,
                    Icons
                        .trending_up,
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child:
                      _summaryCard(
                    'Average',
                    averageSales
                        .toStringAsFixed(
                      0,
                    ),
                    Icons
                        .analytics,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),

            FutureBuilder<String>(
              future:
                  CurrencyHelper
                      .money(
                totalSales,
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
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                );
              },
            ),

            const Text(
              'Total Sales in Period',
            ),

            const SizedBox(
              height: 24,
            ),

            ...trend.map(
              (item) =>
                  _buildTrendRow(
                item,
                maxSales,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(
        12,
      ),
      decoration:
          BoxDecoration(
        borderRadius:
            BorderRadius.circular(
          12,
        ),
        color:
            Colors.grey.shade100,
      ),
      child: Row(
        children: [
          Icon(icon),

          const SizedBox(
            width: 8,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendRow(
    SalesTrendModel item,
    double maxSales,
  ) {
    final double percent =
    maxSales <= 0
        ? 0.0
        : item.sales / maxSales;

    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 14,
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
              Text(
                item.label,
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              Text(
                '${(percent * 100).toStringAsFixed(0)}%',
                style:
                    const TextStyle(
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
            future:
                CurrencyHelper
                    .money(
              item.sales,
            ),
            builder: (
              context,
              snapshot,
            ) {
              return Text(
                snapshot.data ??
                    '0.00',
                style: TextStyle(
                  color: Colors
                      .grey.shade700,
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
            ),
          ),
        ],
      ),
    );
  }
}