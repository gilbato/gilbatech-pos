import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

class TransactionItemTile extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final Map<String, dynamic> item;
  final String currencySymbol;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const TransactionItemTile({
    super.key,
    required this.item,
    required this.currencySymbol,
  });

  //////////////////////////////////////////////////
  // PRODUCT
  //////////////////////////////////////////////////

  Map<String, dynamic> get product {
    try {
      return Map<String, dynamic>.from(
        item['product'] ?? {},
      );
    } catch (_) {
      return {};
    }
  }

  //////////////////////////////////////////////////
  // VALUES
  //////////////////////////////////////////////////

  String get productName {
    return product['name']
            ?.toString()
            .trim()
            .isNotEmpty ==
        true
        ? product['name']
        : 'Unknown Product';
  }

  String get barcode {
    return product['barcode']
            ?.toString()
            .trim()
            .isNotEmpty ==
        true
        ? product['barcode']
        : '--';
  }

  String get sku {
    return product['sku']
            ?.toString()
            .trim()
            .isNotEmpty ==
        true
        ? product['sku']
        : '--';
  }

  int get quantity {
    return item['quantity'] ?? 0;
  }

  double get unitPrice {
    try {
      return ((product['sellingPrice'] ?? 0)
              as num)
          .toDouble();
    } catch (_) {
      return 0;
    }
  }

  double get subtotal {
    return quantity * unitPrice;
  }

  //////////////////////////////////////////////////
  // MONEY
  //////////////////////////////////////////////////

  String money(double value) {
    return NumberFormat(
      '#,##0.00',
    ).format(value);
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 14,
        ),

        padding:
            const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          border: Border.all(
            color:
                DashboardConstants
                    .borderColor,
          ),

          boxShadow:
              DashboardConstants
                  .cardShadow,
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            //////////////////////////////////////////////////
            // HEADER
            //////////////////////////////////////////////////

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Container(
                  width: 60,
                  height: 60,

                  decoration:
                      BoxDecoration(
                    color:
                        DashboardConstants
                            .backgroundColor,

                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),

                  child: Icon(
                    Icons.shopping_bag_rounded,
                    color:
                        DashboardConstants
                            .secondaryColor,
                    size: 28,
                  ),
                ),

                const SizedBox(
                  width: 16,
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      Text(
                        productName,

                        maxLines: 2,

                        overflow:
                            TextOverflow
                                .ellipsis,

                        style:
                            const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight
                                  .w800,
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,

                        children: [
                          _miniTag(
                            Icons.qr_code,
                            barcode,
                          ),

                          _miniTag(
                            Icons.badge,
                            sku,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .end,

                  children: [
                    Text(
                      '$currencySymbol ${money(subtotal)}',

                      style:
                          TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight
                                .w900,
                        color:
                            DashboardConstants
                                .successColor,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      '$quantity × ${money(unitPrice)}',

                      style:
                          TextStyle(
                        fontSize: 11,
                        color: Colors
                            .grey
                            .shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(
              height: 18,
            ),

            //////////////////////////////////////////////////
            // KPI CHIPS
            //////////////////////////////////////////////////

            Wrap(
              spacing: 10,
              runSpacing: 10,

              children: [
                _metricChip(
                  title:
                      'Quantity',
                  value:
                      quantity.toString(),
                  color:
                      DashboardConstants
                          .creditColor,
                ),

                _metricChip(
                  title:
                      'Unit Price',
                  value:
                      '$currencySymbol ${money(unitPrice)}',
                  color:
                      DashboardConstants
                          .successColor,
                ),

                _metricChip(
                  title:
                      'Subtotal',
                  value:
                      '$currencySymbol ${money(subtotal)}',
                  color:
                      DashboardConstants
                          .secondaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // MINI TAG
  //////////////////////////////////////////////////

  Widget _miniTag(
    IconData icon,
    String label,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color:
            DashboardConstants
                .backgroundColor,

        borderRadius:
            BorderRadius.circular(
          30,
        ),
      ),

      child: Row(
        mainAxisSize:
            MainAxisSize.min,

        children: [
          Icon(
            icon,
            size: 14,
            color:
                DashboardConstants
                    .secondaryColor,
          ),

          const SizedBox(
            width: 6,
          ),

          Text(
            label,
            style:
                const TextStyle(
              fontSize: 11,
              fontWeight:
                  FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // KPI CHIP
  //////////////////////////////////////////////////

  Widget _metricChip({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),

      decoration: BoxDecoration(
        color:
            color.withValues(
          alpha: 0.10,
        ),

        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight:
                  FontWeight.w600,
              color:
                  color.withValues(
                alpha: 0.80,
              ),
            ),
          ),

          const SizedBox(
            height: 4,
          ),

          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight:
                  FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}