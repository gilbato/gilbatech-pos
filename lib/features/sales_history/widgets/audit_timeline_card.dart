import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

class AuditTimelineCard extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final DateTime createdAt;
  final bool isRefunded;
  final bool isVoided;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const AuditTimelineCard({
    super.key,
    required this.createdAt,
    required this.isRefunded,
    required this.isVoided,
  });

  //////////////////////////////////////////////////
  // FORMAT DATE
  //////////////////////////////////////////////////

  String formatDate(DateTime date) {
    try {
      return DateFormat(
        'dd MMM yyyy • hh:mm a',
      ).format(date);
    } catch (_) {
      return '--';
    }
  }

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  String get transactionStatus {
    if (isRefunded) {
      return 'Refunded Transaction';
    }

    if (isVoided) {
      return 'Voided Transaction';
    }

    return 'Completed Transaction';
  }

  //////////////////////////////////////////////////
  // STATUS COLOR
  //////////////////////////////////////////////////

  Color get statusColor {
    if (isRefunded) {
      return DashboardConstants.refundColor;
    }

    if (isVoided) {
      return DashboardConstants.dangerColor;
    }

    return DashboardConstants.successColor;
  }

  //////////////////////////////////////////////////
  // TIMELINE
  //////////////////////////////////////////////////

  List<Map<String, dynamic>> get timeline {
    return [
      {
        'title': 'Transaction Created',
        'subtitle': formatDate(createdAt),
        'icon': Icons.receipt_long_rounded,
        'color': DashboardConstants.successColor,
      },

      {
        'title': 'Receipt Generated',
        'subtitle': 'Enterprise receipt successfully created',
        'icon': Icons.print_rounded,
        'color': AppColors.primary,
      },

      if (isRefunded)
        {
          'title': 'Transaction Refunded',
          'subtitle':
              'Inventory restored and audit logged',
          'icon': Icons.undo_rounded,
          'color':
              DashboardConstants.refundColor,
        },

      if (isVoided)
        {
          'title': 'Transaction Voided',
          'subtitle':
              'Governance authorization completed',
          'icon': Icons.block_rounded,
          'color':
              DashboardConstants.dangerColor,
        },

      {
        'title': 'Enterprise Audit Logged',
        'subtitle':
            'Transaction permanently recorded in audit ledger',
        'icon':
            Icons.verified_user_rounded,
        'color':
            DashboardConstants.creditColor,
      },
    ];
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
                        AppColors.primary
                            .withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),

                  child: const Icon(
                    Icons.history_rounded,
                    color:
                        AppColors.primary,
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
                        'Enterprise Audit Timeline',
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
                        transactionStatus,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              FontWeight.w600,
                          color: Colors
                              .grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        AppColors.primary
                            .withValues(
                      alpha: 0.10,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),
                  ),
                  child: Text(
                    '${timeline.length} Events',
                    style:
                        const TextStyle(
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w700,
                      color:
                          AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 22,
            ),

            //////////////////////////////////////////////////
            // GOVERNANCE BANNER
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(16),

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

              child: Row(
                children: [
                  Icon(
                    isRefunded
                        ? Icons.undo_rounded
                        : isVoided
                            ? Icons.block_rounded
                            : Icons
                                .verified_rounded,
                    color: statusColor,
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child: Text(
                      isRefunded
                          ? 'Refund transaction recorded and inventory restored successfully.'
                          : isVoided
                              ? 'Voided transaction approved and permanently logged.'
                              : 'Transaction protected by enterprise audit controls.',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // TIMELINE
            //////////////////////////////////////////////////

            ListView.separated(
              shrinkWrap: true,

              physics:
                  const NeverScrollableScrollPhysics(),

              itemCount:
                  timeline.length,

              separatorBuilder:
                  (_, __) =>
                      const SizedBox(
                height: 18,
              ),

              itemBuilder:
                  (context, index) {
                final item =
                    timeline[index];

                final Color itemColor =
                    item['color'] as Color;

                final IconData itemIcon =
                    item['icon'] as IconData;

                final bool isLast =
                    index ==
                        timeline.length -
                            1;

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      //////////////////////////////////////////////////
                      // TIMELINE SIDE
                      //////////////////////////////////////////////////

                      Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,

                            decoration:
                                BoxDecoration(
                              color:
                                  itemColor
                                      .withValues(
                                alpha: 0.12,
                              ),

                              borderRadius:
                                  BorderRadius.circular(
                                16,
                              ),
                            ),

                            child: Icon(
                              itemIcon,
                              color:
                                  itemColor,
                            ),
                          ),

                          if (!isLast)
                            Expanded(
                              child:
                                  Container(
                                width: 2,

                                margin:
                                    const EdgeInsets.symmetric(
                                  vertical:
                                      8,
                                ),

                                decoration:
                                    BoxDecoration(
                                  gradient:
                                      LinearGradient(
                                    begin:
                                        Alignment
                                            .topCenter,
                                    end:
                                        Alignment
                                            .bottomCenter,
                                    colors: [
                                      Colors
                                          .grey
                                          .shade300,
                                      Colors
                                          .grey
                                          .shade100,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(
                        width: 16,
                      ),

                      //////////////////////////////////////////////////
                      // CONTENT
                      //////////////////////////////////////////////////

                      Expanded(
                        child: Padding(
                          padding:
                              const EdgeInsets.only(
                            top: 4,
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              Text(
                                item['title']
                                    as String,

                                style:
                                    const TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                      FontWeight
                                          .w800,
                                  color: Color(
                                    0xFF111827,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 6,
                              ),

                              Text(
                                item['subtitle']
                                    as String,

                                style:
                                    TextStyle(
                                  fontSize: 12,
                                  color: Colors
                                      .grey
                                      .shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}