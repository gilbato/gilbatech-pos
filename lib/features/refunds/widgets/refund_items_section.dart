import 'package:flutter/material.dart';

import '../models/refund_item_model.dart';
import 'refund_item_card.dart';

class RefundItemsSection extends StatelessWidget {
  final List<RefundItemModel> items;

  final void Function(
    int index,
    int quantity,
  ) onQuantityChanged;

  const RefundItemsSection({
    super.key,
    required this.items,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    //////////////////////////////////////////////////
    // EMPTY STATE
    //////////////////////////////////////////////////

    if (items.isEmpty) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(14),
        ),
        child: Padding(
          padding:
              const EdgeInsets.all(32),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: const [

              Icon(
                Icons.inventory_2_outlined,
                size: 60,
                color: Colors.grey,
              ),

              SizedBox(height: 16),

              Text(
                'No Refundable Items',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'This sale does not contain any items available for refund.',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  color:
                      Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    //////////////////////////////////////////////////
    // CONTENT
    //////////////////////////////////////////////////

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(14),
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            //////////////////////////////////////////////////
            // HEADER
            //////////////////////////////////////////////////

            Row(
              children: [

                const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.blue,
                ),

                const SizedBox(width: 10),

                const Expanded(
                  child: Text(
                    'Refund Items',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        Colors.blue.shade50,
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),
                  child: Text(
                    '${items.length} Item${items.length == 1 ? '' : 's'}',
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            //////////////////////////////////////////////////
            // ITEM LIST
            //////////////////////////////////////////////////

            ListView.separated(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              itemCount: items.length,

              separatorBuilder:
                  (_, __) =>
                      const SizedBox(
                height: 12,
              ),

              itemBuilder:
                  (context, index) {
                final item =
                    items[index];

                return RefundItemCard(
                  item: item,

                  onIncrease: () {
                    onQuantityChanged(
                      index,
                      item.refundQuantity +
                          1,
                    );
                  },

                  onDecrease: () {
                    onQuantityChanged(
                      index,
                      item.refundQuantity -
                          1,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}