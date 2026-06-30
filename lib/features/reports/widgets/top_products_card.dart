import 'package:flutter/material.dart';

import '../models/top_product_model.dart';

class TopProductsCard
    extends StatelessWidget {
  final List<TopProductModel>
      products;

  const TopProductsCard({
    super.key,
    required this.products,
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
              'Top Products',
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
              'Best performing products',
              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            if (products.isEmpty)
              const Center(
                child: Padding(
                  padding:
                      EdgeInsets.all(
                    20,
                  ),
                  child: Text(
                    'No sales data available',
                  ),
                ),
              ),

            if (products.isNotEmpty)
              ...List.generate(
                products.length,
                (index) {
                  final product =
                      products[index];

                  return _productTile(
                    rank: index + 1,
                    product:
                        product,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _productTile({
    required int rank,
    required TopProductModel
        product,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 16,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration:
                BoxDecoration(
              shape:
                  BoxShape.circle,
              color:
                  _rankColor(
                rank,
              ),
            ),
            child: Center(
              child: Text(
                '$rank',
                style:
                    const TextStyle(
                  color:
                      Colors.white,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  'Units Sold',
                  style:
                      TextStyle(
                    fontSize: 12,
                    color: Colors
                        .grey
                        .shade600,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .end,
            children: [
              Text(
                product.quantity
                    .toString(),
                style:
                    const TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const Text(
                'Qty',
                style: TextStyle(
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _rankColor(
    int rank,
  ) {
    switch (rank) {
      case 1:
        return Colors.amber;

      case 2:
        return Colors.grey;

      case 3:
        return Colors.brown;

      default:
        return Colors.blue;
    }
  }
}