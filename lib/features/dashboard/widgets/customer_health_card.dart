import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dashboard_summary_model.dart';
import '../utils/dashboard_constants.dart';

class CustomerHealthCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const CustomerHealthCard({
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

    final hasRisk =
        summary.highRiskCustomers > 0;

    final hasBlacklist =
        summary.blockedCustomers > 0;

    final needsAttention =
        hasDebt ||
        hasRisk ||
        hasBlacklist;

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
                Icons.people_alt_outlined,
                color:
                    DashboardConstants.primary,
              ),

              SizedBox(width: 8),

              Text(
                'CUSTOMER HEALTH',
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
                child: _CustomerTile(
                  title: 'Customers',
                  value: summary
                      .totalCustomers
                      .toString(),
                  icon: Icons.people,
                  color: Colors.blue,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _CustomerTile(
                  title: 'Outstanding',
                  value: money(
                    summary
                        .outstandingCredit,
                  ),
                  icon:
                      Icons.account_balance_wallet,
                  color:
                      hasDebt
                          ? Colors.orange
                          : Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [

              Expanded(
                child: _CustomerTile(
                  title: 'High Risk',
                  value: summary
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

              const SizedBox(width: 12),

              Expanded(
                child: _CustomerTile(
                  title: 'Blacklisted',
                  value: summary
                      .blockedCustomers
                      .toString(),
                  icon:
                      Icons.block,
                  color:
                      hasBlacklist
                          ? Colors.red
                          : Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          //////////////////////////////////////////////////
          // STATUS MESSAGE
          //////////////////////////////////////////////////

          Container(
            padding:
                const EdgeInsets.all(
              14,
            ),

            decoration:
                BoxDecoration(

              color:
                  needsAttention
                      ? Colors.orange
                          .withValues(
                          alpha: 0.08,
                        )
                      : Colors.green
                          .withValues(
                          alpha: 0.08,
                        ),

              borderRadius:
                  BorderRadius.circular(
                16,
              ),

              border: Border.all(

                color:
                    needsAttention
                        ? Colors.orange
                            .withValues(
                            alpha: 0.15,
                          )
                        : Colors.green
                            .withValues(
                            alpha: 0.15,
                          ),
              ),
            ),

            child: Row(

              children: [

                Icon(
                  needsAttention
                      ? Icons.warning_amber
                      : Icons.check_circle,
                  color:
                      needsAttention
                          ? Colors.orange
                          : Colors.green,
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child: Text(

                    needsAttention

                        ? 'Customer portfolio requires attention. Review outstanding balances, high-risk customers, and blacklist activity.'

                        : 'Customer portfolio is healthy. No outstanding debt, high-risk customers, or blacklist concerns detected.',

                    style:
                        const TextStyle(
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
// CUSTOMER TILE
//////////////////////////////////////////////////

class _CustomerTile extends StatelessWidget {

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _CustomerTile({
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

            decoration:
                BoxDecoration(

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

          const SizedBox(
            height: 14,
          ),

          Text(
            value,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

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