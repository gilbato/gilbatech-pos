import 'package:flutter/material.dart';

import '../models/refund_item_model.dart';
import '../../../shared/utils/currency_helper.dart';

class RefundItemCard extends StatelessWidget {
  final RefundItemModel item;

  final VoidCallback onIncrease;

  final VoidCallback onDecrease;

  const RefundItemCard({
    super.key,
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(16),
        side: BorderSide(
          color:
              Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            //////////////////////////////////////////////////
            // PRODUCT
            //////////////////////////////////////////////////

            Row(
              children: [

                CircleAvatar(
                  radius: 22,
                  child: Text(
                    item.productName
                        .substring(0, 1)
                        .toUpperCase(),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Text(
                        item.productName,
                        style: theme
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                      ),

                      if (item.sku
                          .isNotEmpty)
                        Text(
                          item.sku,
                          style: theme
                              .textTheme
                              .bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            //////////////////////////////////////////////////
            // STATUS
            //////////////////////////////////////////////////

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [

                _chip(
                  'Sold',
                  item.soldQuantity
                      .toString(),
                ),

                _chip(
                  'Refunded',
                  item
                      .alreadyRefundedQuantity
                      .toString(),
                ),

                _chip(
                  'Remaining',
                  item
                      .remainingQuantity
                      .toString(),
                ),
              ],
            ),

            const SizedBox(height: 20),

            //////////////////////////////////////////////////
// PRICE
//////////////////////////////////////////////////

Row(
  children: [

    Expanded(
      child: _currencyTile(
        'Unit Price',
        item.unitPrice,
      ),
    ),

    const SizedBox(width: 12),

    Expanded(
      child: _currencyTile(
        'Refund Value',
        item.refundValue,
        highlight: true,
      ),
    ),
  ],
),

const SizedBox(height: 20),

            //////////////////////////////////////////////////
            // QUANTITY PICKER
            //////////////////////////////////////////////////

            Container(
              decoration:
                  BoxDecoration(
                borderRadius:
                    BorderRadius
                        .circular(30),
                color:
                    Colors.grey.shade100,
              ),
              child: Row(
                children: [

                  IconButton(
                    onPressed:
                        item.refundQuantity ==
                                0
                            ? null
                            : onDecrease,
                    icon: const Icon(
                      Icons.remove,
                    ),
                  ),

                  Expanded(
                    child: Center(
                      child: Text(
                        item.refundQuantity
                            .toString(),
                        style:
                            const TextStyle(
                          fontSize: 22,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed:
                        item.refundQuantity >=
                                item
                                    .remainingQuantity
                            ? null
                            : onIncrease,
                    icon: const Icon(
                      Icons.add,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            //////////////////////////////////////////////////
            // INVENTORY
            //////////////////////////////////////////////////

           if (item.restoreInventory)
  Container(
    margin: const EdgeInsets.only(
      top: 4,
    ),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.green.shade50,
      borderRadius:
          BorderRadius.circular(12),
      border: Border.all(
        color: Colors.green.shade300,
      ),
    ),
    child: Row(
      children: const [

        Icon(
          Icons.inventory_2_outlined,
          color: Colors.green,
          size: 20,
        ),

        SizedBox(width: 10),

        Expanded(
          child: Text(
            'Inventory will be restored after this refund.',
            style: TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
// CHIP
//////////////////////////////////////////////////

Widget _chip(
  String title,
  String value,
) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 8,
    ),
    decoration: BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius:
          BorderRadius.circular(20),
      border: Border.all(
        color: Colors.blue.shade200,
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [

        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade700,
            fontWeight:
                FontWeight.w600,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

//////////////////////////////////////////////////
// CURRENCY TILE
//////////////////////////////////////////////////

Widget _currencyTile(
  String title,
  double amount, {
  bool highlight = false,
}) {
  return FutureBuilder<String>(
    future: CurrencyHelper.money(amount),
    builder: (_, snapshot) {
      return _valueTile(
        title,
        snapshot.data ?? '...',
        highlight: highlight,
      );
    },
  );
}

  //////////////////////////////////////////////////
// VALUE TILE
//////////////////////////////////////////////////

Widget _valueTile(
  String title,
  String value, {
  bool highlight = false,
}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: highlight
          ? Colors.green.shade50
          : Colors.grey.shade100,
      borderRadius:
          BorderRadius.circular(14),
      border: Border.all(
        color: highlight
            ? Colors.green.shade300
            : Colors.grey.shade300,
      ),
    ),
    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
            fontWeight:
                FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          value,
          style: TextStyle(
            fontSize:
                highlight ? 18 : 16,
            fontWeight:
                FontWeight.bold,
            color: highlight
                ? Colors.green.shade700
                : Colors.black87,
          ),
        ),
      ],
    ),
  );
}
}