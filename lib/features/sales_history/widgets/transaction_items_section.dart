import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import 'transaction_item_tile.dart';

class TransactionItemsSection extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final List<dynamic> items;
  final String currencySymbol;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const TransactionItemsSection({
    super.key,
    required this.items,
    required this.currencySymbol,
  });

  //////////////////////////////////////////////////
  // SAFE ITEMS
  //////////////////////////////////////////////////

  List<Map<String, dynamic>> get safeItems {
    try {
      return items
          .where((e) => e != null)
          .map(
            (e) => Map<String, dynamic>.from(e),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(22),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(28),

          border: Border.all(
            color:
                DashboardConstants.borderColor,
          ),

          boxShadow:
              DashboardConstants.cardShadow,
        ),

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
                  width: 56,
                  height: 56,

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
                    Icons.inventory_2_rounded,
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
                      const Text(
                        'Inventory Traceability',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.w800,
                          color:
                              Color(0xFF111827),
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        'Products included in this transaction',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors
                              .grey
                              .shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                //////////////////////////////////////////////////
                // ITEM COUNT BADGE
                //////////////////////////////////////////////////

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),

                  decoration:
                      BoxDecoration(
                    color:
                        DashboardConstants
                            .secondaryColor
                            .withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),
                  ),

                  child: Text(
                    '${safeItems.length} Item(s)',
                    style: TextStyle(
                      color:
                          DashboardConstants
                              .secondaryColor,
                      fontWeight:
                          FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // EMPTY STATE
            //////////////////////////////////////////////////

            if (safeItems.isEmpty)
              _buildEmptyState(),

            //////////////////////////////////////////////////
            // ITEMS
            //////////////////////////////////////////////////

            if (safeItems.isNotEmpty)
              ListView.separated(
                shrinkWrap: true,

                physics:
                    const NeverScrollableScrollPhysics(),

                itemCount:
                    safeItems.length,

                separatorBuilder:
                    (_, __) =>
                        const SizedBox(
                  height: 4,
                ),

                itemBuilder:
                    (
                  context,
                  index,
                ) {
                  try {
                    return TransactionItemTile(
                      item:
                          safeItems[index],

                      currencySymbol:
                          currencySymbol,
                    );
                  } catch (_) {
                    return _buildCorruptedItemCard();
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // EMPTY STATE
  //////////////////////////////////////////////////

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(32),

      decoration: BoxDecoration(
        color:
            DashboardConstants
                .backgroundColor,

        borderRadius:
            BorderRadius.circular(
          24,
        ),
      ),

      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 60,
            color:
                Colors.grey.shade400,
          ),

          const SizedBox(
            height: 16,
          ),

          const Text(
            'No Transaction Items Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            'Inventory traceability data is unavailable for this transaction.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color:
                  Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // CORRUPTED ITEM
  //////////////////////////////////////////////////

  Widget _buildCorruptedItemCard() {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color:
            DashboardConstants
                .dangerColor
                .withValues(
          alpha: 0.08,
        ),

        borderRadius:
            BorderRadius.circular(
          20,
        ),

        border: Border.all(
          color:
              DashboardConstants
                  .dangerColor
                  .withValues(
            alpha: 0.20,
          ),
        ),
      ),

      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color:
                DashboardConstants
                    .dangerColor,
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Text(
              'Corrupted transaction item detected and could not be loaded.',
              style: TextStyle(
                fontWeight:
                    FontWeight.w700,
                color:
                    Colors.red.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}