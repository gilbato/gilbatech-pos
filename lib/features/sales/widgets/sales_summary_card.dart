import 'package:flutter/material.dart';

class SalesSummaryCard extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final int items;
  final double total;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const SalesSummaryCard({
    super.key,
    required this.items,
    required this.total,
  });

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,

      child: Container(
        //////////////////////////////////////////////////
        // IMPORTANT:
        // FULL WIDTH + SAFE CONSTRAINTS
        //////////////////////////////////////////////////

        width: double.infinity,

        padding: const EdgeInsets.all(
          18,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:
                0.03,
              ),

              blurRadius: 6,

              offset: const Offset(
                0,
                4,
              ),
            ),
          ],
        ),

        child: IntrinsicHeight(
          child: Column(
            //////////////////////////////////////////////////
            // SAFE:
            // NO Expanded
            // NO Flexible
            // NO Stack
            //////////////////////////////////////////////////

            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            mainAxisSize:
                MainAxisSize.min,

            children: [
              //////////////////////////////////////////////////
              // ITEMS ROW
              //////////////////////////////////////////////////

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Items',

                      overflow:
                          TextOverflow.ellipsis,

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Text(
                    items.toString(),

                    maxLines: 1,

                    overflow:
                        TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 18,
              ),

              //////////////////////////////////////////////////
              // DIVIDER
              //////////////////////////////////////////////////

              Divider(
                color:
                    Colors.grey.shade300,
                height: 1,
              ),

              const SizedBox(
                height: 18,
              ),

              //////////////////////////////////////////////////
              // TOTAL ROW
              //////////////////////////////////////////////////

              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.center,

                children: [
                  const Expanded(
                    child: Text(
                      'Total',

                      overflow:
                          TextOverflow.ellipsis,

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Flexible(
                    child: Text(
                      total
                          .toStringAsFixed(
                        2,
                      ),

                      textAlign:
                          TextAlign.end,

                      maxLines: 1,

                      overflow:
                          TextOverflow.ellipsis,

                      style:
                          const TextStyle(
                        fontSize: 30,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}