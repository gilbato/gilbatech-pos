import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/receipt_model.dart';

class ReceiptItemsTable extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptItemsTable({
    super.key,
    required this.receipt,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final NumberFormat currency =
        NumberFormat('#,##0.00');

    final double totalQuantity =
        receipt.items.fold<double>(
      0.0,
      (sum, item) => sum + item.quantity,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF2A2A2A)
            : Colors.white,
        borderRadius:
            BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.08,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            //////////////////////////////////////////////////
            // HEADER
            //////////////////////////////////////////////////

            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.all(
                    10,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        Colors.blue.shade50,
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),
                  child: Icon(
                    Icons.shopping_cart,
                    color:
                        Colors.blue.shade700,
                  ),
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: Text(
                    'PURCHASED ITEMS',
                    overflow:
                        TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration:
                      BoxDecoration(
                    color: Colors.blue
                        .withValues(
                      alpha: 0.10,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),
                  child: Text(
                    '${receipt.itemCount} Items',
                    style:
                        const TextStyle(
                      color:
                          Colors.blue,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            //////////////////////////////////////////////////
            // EMPTY STATE
            //////////////////////////////////////////////////

            if (receipt.items.isEmpty)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(
                  30,
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.inventory_2,
                      size: 60,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No Items Found',
                    ),
                  ],
                ),
              )
            else ...[
              //////////////////////////////////////////////////
              // TABLE HEADER
              //////////////////////////////////////////////////

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration:
                    BoxDecoration(
                  color: isDark
                      ? Colors.white
                          .withValues(
                          alpha: 0.08,
                        )
                      : Colors
                          .grey.shade100,
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        'ITEM',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'QTY',
                        textAlign:
                            TextAlign.center,
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'PRICE',
                        textAlign:
                            TextAlign.right,
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'TOTAL',
                        textAlign:
                            TextAlign.right,
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              //////////////////////////////////////////////////
              // ITEMS
              //////////////////////////////////////////////////

              ...receipt.items.asMap().entries.map(
                (entry) {
                  final int index =
                      entry.key;

                  final item =
                      entry.value;

                  return Container(
                    margin:
                        const EdgeInsets.only(
                      bottom: 6,
                    ),
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration:
                        BoxDecoration(
                      color: index.isEven
                          ? Colors.transparent
                          : isDark
                              ? Colors.white
                                  .withValues(
                                  alpha:
                                      0.03,
                                )
                              : Colors
                                  .grey
                                  .shade50,
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            item.productName,
                            maxLines: 3,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight
                                      .w600,
                            ),
                          ),
                        ),

                        Expanded(
                          flex: 2,
                          child: Text(
                            item.quantity
                                .toStringAsFixed(
                              0,
                            ),
                            textAlign:
                                TextAlign.center,
                          ),
                        ),

                        Expanded(
                          flex: 3,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment:
                                Alignment
                                    .centerRight,
                            child: Text(
                              currency.format(
                                item.price,
                              ),
                              textAlign:
                                  TextAlign.right,
                            ),
                          ),
                        ),

                        Expanded(
                          flex: 3,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment:
                                Alignment
                                    .centerRight,
                            child: Text(
                              currency.format(
                                item.total,
                              ),
                              textAlign:
                                  TextAlign.right,
                              style:
                                  const TextStyle(
                                color:
                                    Colors.blue,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              Divider(
                color:
                    Colors.grey.shade300,
              ),

              const SizedBox(height: 8),

              //////////////////////////////////////////////////
              // SUMMARY
              //////////////////////////////////////////////////

              _summaryRow(
                'Items',
                receipt.itemCount
                    .toString(),
              ),

              _summaryRow(
                'Quantity',
                totalQuantity
                    .toStringAsFixed(0),
              ),

              _summaryRow(
                'Subtotal',
                currency.format(
                  receipt.subtotal,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign:
                  TextAlign.right,
              overflow:
                  TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}