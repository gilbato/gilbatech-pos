import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dashboard_summary_model.dart';
import '../utils/dashboard_constants.dart';

class CreditSummaryCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const CreditSummaryCard({
    super.key,
    required this.summary,
  });

  String money(double value) {
    return '${summary.currencySymbol} '
        '${NumberFormat('#,##0.00').format(value)}';
  }

  @override
  Widget build(BuildContext context) {

    final hasDebt =
        summary.outstandingCredit > 0;

    final hasOverdue =
        summary.overdueCredit > 0;

    final hasRisk =
        summary.highRiskCustomers > 0;

    return Container(
      padding: const EdgeInsets.all(20),

      decoration:
          DashboardConstants.cardDecoration(),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          Row(
            children: const [

              Icon(
                Icons.account_balance_wallet,
                color:
                    DashboardConstants.primary,
              ),

              SizedBox(width: 8),

              Text(
                'CREDIT MANAGEMENT',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // KPI GRID
          //////////////////////////////////////////////////

          Row(
            children: [

              Expanded(
                child: _CreditTile(
                  title: 'Credit Sales',
                  value: money(
                    summary.totalCreditSales,
                  ),
                  icon:
                      Icons.receipt_long,
                  color: Colors.orange,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _CreditTile(
                  title: 'Outstanding',
                  value: money(
                    summary.outstandingCredit,
                  ),
                  icon:
                      Icons.account_balance_wallet,
                  color:
                      hasDebt
                          ? Colors.red
                          : Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [

              Expanded(
                child: _CreditTile(
                  title: 'Overdue',
                  value: money(
                    summary.overdueCredit,
                  ),
                  icon:
                      Icons.warning_amber,
                  color:
                      hasOverdue
                          ? Colors.red
                          : Colors.green,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _CreditTile(
                  title: 'High Risk',
                  value:
                      summary
                          .highRiskCustomers
                          .toString(),
                  icon:
                      Icons.person_off,
                  color:
                      hasRisk
                          ? Colors.red
                          : Colors.green,
                ),
              ),
            ],
          ),

          //////////////////////////////////////////////////
          // BLACKLIST
          //////////////////////////////////////////////////

          if (summary.blockedCustomers > 0) ...[

            const SizedBox(height: 16),

            Container(

              padding:
                  const EdgeInsets.all(
                14,
              ),

              decoration:
                  BoxDecoration(

                color:
                    Colors.orange.withValues(
                  alpha: 0.08,
                ),

                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),

              child: Row(

                children: [

                  const Icon(
                    Icons.block,
                    color: Colors.orange,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      '${summary.blockedCustomers} customer(s) are currently blacklisted.',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          //////////////////////////////////////////////////
          // CREDIT ALERTS
          //////////////////////////////////////////////////

          if (summary.alerts.isNotEmpty) ...[

            const SizedBox(height: 16),

            Container(

              padding:
                  const EdgeInsets.all(
                14,
              ),

              decoration:
                  BoxDecoration(

                color:
                    Colors.orange.withValues(
                  alpha: 0.08,
                ),

                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
              ),

              child: Row(

                children: [

                  const Icon(
                    Icons.notifications_active,
                    color: Colors.orange,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      '${summary.alerts.length} active credit alert(s) require attention.',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          //////////////////////////////////////////////////
          // STATUS
          //////////////////////////////////////////////////

          const SizedBox(height: 18),

          Container(

            padding:
                const EdgeInsets.all(
              14,
            ),

            decoration:
                BoxDecoration(

              color:
                  (hasDebt ||
                          hasOverdue ||
                          hasRisk)
                      ? Colors.red.withValues(
                          alpha: 0.08,
                        )
                      : Colors.green.withValues(
                          alpha: 0.08,
                        ),

              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),

            child:

                (hasDebt ||
                        hasOverdue ||
                        hasRisk)

                    ? Column(

                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          const Row(

                            children: [

                              Icon(
                                Icons.warning_amber,
                                color:
                                    Colors.red,
                              ),

                              SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  'Credit portfolio requires attention.',
                                  style:
                                      TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (hasDebt)
                            Padding(
                              padding:
                                  const EdgeInsets.only(
                                top: 8,
                              ),
                              child: Text(
                                '• Outstanding debt: ${money(summary.outstandingCredit)}',
                              ),
                            ),

                          if (hasOverdue)
                            Padding(
                              padding:
                                  const EdgeInsets.only(
                                top: 4,
                              ),
                              child: Text(
                                '• Overdue debt: ${money(summary.overdueCredit)}',
                              ),
                            ),

                          if (hasRisk)
                            Padding(
                              padding:
                                  const EdgeInsets.only(
                                top: 4,
                              ),
                              child: Text(
                                '• High-risk customers: ${summary.highRiskCustomers}',
                              ),
                            ),
                        ],
                      )

                    : const Row(

                        children: [

                          Icon(
                            Icons.check_circle,
                            color:
                                Colors.green,
                          ),

                          SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              'Credit portfolio is healthy. No overdue balances or high-risk customers detected.',
                              style:
                                  TextStyle(
                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// CREDIT TILE
//////////////////////////////////////////////////

class _CreditTile extends StatelessWidget {

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _CreditTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      padding:
          const EdgeInsets.all(
        18,
      ),

      decoration: BoxDecoration(

        color:
            color.withValues(
          alpha: 0.08,
        ),

        borderRadius:
            BorderRadius.circular(
          20,
        ),

        border: Border.all(
          color:
              color.withValues(
            alpha: 0.12,
          ),
        ),
      ),

      child: Column(

        children: [

          Container(

            width: 56,
            height: 56,

            decoration: BoxDecoration(

              color:
                  color.withValues(
                alpha: 0.15,
              ),

              shape:
                  BoxShape.circle,
            ),

            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            value,
            textAlign:
                TextAlign.center,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            title,
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              color:
                  DashboardConstants
                      .textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}