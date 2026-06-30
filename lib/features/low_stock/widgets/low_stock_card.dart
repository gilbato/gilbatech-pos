import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/low_stock_alert_model.dart';

class LowStockCard
    extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final LowStockAlertModel
      alert;

  //////////////////////////////////////////////////
  // ACTION
  //////////////////////////////////////////////////

  final VoidCallback?
      onTap;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const LowStockCard({
    super.key,

    required this.alert,

    this.onTap,
  });

  //////////////////////////////////////////////////
  // STATUS COLOR
  //////////////////////////////////////////////////

  Color get statusColor {
    if (alert.isCritical) {
      return Colors.red;
    }

    return Colors.orange;
  }

  //////////////////////////////////////////////////
  // STATUS TEXT
  //////////////////////////////////////////////////

  String get statusText {
    if (alert.isCritical) {
      return 'OUT OF STOCK';
    }

    return 'LOW STOCK';
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return InkWell(
      borderRadius:
          BorderRadius.circular(
        24,
      ),

      onTap: onTap,

      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 16,
        ),

        padding:
            const EdgeInsets.all(
          18,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          border: Border.all(
            color:
                statusColor
                    .withValues(alpha:
              0.18,
            ),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(alpha:
                0.04,
              ),

              blurRadius: 12,

              offset:
                  const Offset(
                0,
                4,
              ),
            ),
          ],
        ),

        child: Row(
          children: [
            //////////////////////////////////////////////////
            // ICON
            //////////////////////////////////////////////////

            Container(
              width: 58,

              height: 58,

              decoration:
                  BoxDecoration(
                color:
                    statusColor
                        .withValues(alpha:
                  0.12,
                ),

                shape:
                    BoxShape.circle,
              ),

              child: Icon(
                alert.isCritical
                    ? Icons.warning
                    : Icons.inventory_2,

                color:
                    statusColor,

                size: 30,
              ),
            ),

            const SizedBox(
              width: 16,
            ),

            //////////////////////////////////////////////////
            // CONTENT
            //////////////////////////////////////////////////

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [
                  //////////////////////////////////////////////////
                  // PRODUCT
                  //////////////////////////////////////////////////

                  Text(
                    alert.productName,

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        const TextStyle(
                      fontSize: 17,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  //////////////////////////////////////////////////
                  // CATEGORY
                  //////////////////////////////////////////////////

                  Text(
                    alert.category,

                    style: TextStyle(
                      color:
                          Colors.grey
                              .shade600,

                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  //////////////////////////////////////////////////
                  // STOCK INFO
                  //////////////////////////////////////////////////

                  Row(
                    children: [
                      //////////////////////////////////////////////////
                      // CURRENT
                      //////////////////////////////////////////////////

                      Text(
                        'Stock: ${alert.currentStock.toStringAsFixed(0)}',

                        style:
                            TextStyle(
                          color:
                              statusColor,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        width: 14,
                      ),

                      //////////////////////////////////////////////////
                      // MINIMUM
                      //////////////////////////////////////////////////

                      Text(
                        'Min: ${alert.minimumStock.toStringAsFixed(0)}',

                        style:
                            TextStyle(
                          color: Colors
                              .grey
                              .shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            //////////////////////////////////////////////////
            // BADGE
            //////////////////////////////////////////////////

            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 12,

                vertical: 7,
              ),

              decoration:
                  BoxDecoration(
                color:
                    statusColor,

                borderRadius:
                    BorderRadius.circular(
                  30,
                ),
              ),

              child: Text(
                statusText,

                style:
                    const TextStyle(
                  color:
                      Colors.white,

                  fontSize: 11,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}