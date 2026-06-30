import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';
import '../models/inventory_analytics_model.dart';

class InventoryAnalyticsCard
    extends StatelessWidget {
  final InventoryAnalyticsModel
      analytics;

  const InventoryAnalyticsCard({
    super.key,
    required this.analytics,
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
              'Inventory Intelligence',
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
              'Inventory health and stock valuation',
              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            _infoRow(
              'Total Products',
              analytics
                  .totalProducts
                  .toString(),
            ),

            _infoRow(
              'Low Stock Items',
              analytics
                  .lowStockProducts
                  .toString(),
            ),

            _infoRow(
              'Out Of Stock',
              analytics
                  .outOfStockProducts
                  .toString(),
            ),

            _currencyRow(
              'Inventory Value',
              analytics
                  .inventoryValue,
            ),

            const SizedBox(
              height: 24,
            ),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                const Text(
                  'Stock Health Score',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),

                Text(
                  '${analytics.stockHealthScore.toStringAsFixed(0)}%',
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 10,
            ),

            ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
              child:
                  LinearProgressIndicator(
                value:
                    analytics
                            .stockHealthScore /
                        100,
                minHeight: 12,
                backgroundColor:
                    Colors.grey
                        .shade200,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              _healthMessage(
                analytics
                    .stockHealthScore,
              ),
              style: TextStyle(
                color:
                    Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(title),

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
    );
  }

  Widget _currencyRow(
    String title,
    double value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(title),

          Flexible(
            child:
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
                      '0.00',
                  textAlign:
                      TextAlign.end,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _healthMessage(
    double score,
  ) {
    if (score >= 90) {
      return 'Excellent inventory health';
    }

    if (score >= 75) {
      return 'Good inventory condition';
    }

    if (score >= 60) {
      return 'Inventory needs attention';
    }

    return 'Critical inventory status';
  }
}