import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import 'sale_status_chip.dart';

class SaleDetailsHeader extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final String receiptNumber;
  final DateTime createdAt;
  final double total;
  final double balance;

  final bool isRefunded;
  final bool isVoided;
  final bool isHeld;

  //////////////////////////////////////////////////
  // SETTINGS
  //////////////////////////////////////////////////

  final String currencySymbol;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const SaleDetailsHeader({
    super.key,
    required this.receiptNumber,
    required this.createdAt,
    required this.total,
    required this.balance,
    required this.isRefunded,
    required this.isVoided,
    required this.isHeld,
    required this.currencySymbol,
  });

  //////////////////////////////////////////////////
  // FORMATTERS
  //////////////////////////////////////////////////

  String formatMoney(double value) {
    return NumberFormat(
      '#,##0.00',
    ).format(value);
  }

  String formatDate(DateTime date) {
    return DateFormat(
      'dd MMM yyyy • hh:mm a',
    ).format(date);
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: double.infinity,

        padding: const EdgeInsets.all(24),

        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(28),

          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              const Color(0xFF1E40AF),
            ],
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.12,
              ),
              blurRadius: 18,
              offset: const Offset(
                0,
                8,
              ),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            //////////////////////////////////////////////////
            // TOP BAR
            //////////////////////////////////////////////////

            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.all(
                    14,
                  ),
                  decoration:
                      BoxDecoration(
                    color: Colors.white
                        .withValues(
                      alpha: 0.15,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      16,
                    ),
                  ),
                  child: const Icon(
                    Icons.receipt_long,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                const Spacer(),

                SaleStatusChip(
                  isRefunded:
                      isRefunded,
                  isVoided:
                      isVoided,
                  isHeld:
                      isHeld,
                  balance:
                      balance,
                ),
              ],
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // RECEIPT LABEL
            //////////////////////////////////////////////////

            Text(
              'Receipt Number',
              style: TextStyle(
                color: Colors.white
                    .withValues(
                  alpha: 0.80,
                ),
                fontSize: 12,
              ),
            ),

            const SizedBox(
              height: 4,
            ),

            Text(
              receiptNumber,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight:
                    FontWeight.w900,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            //////////////////////////////////////////////////
            // DATE
            //////////////////////////////////////////////////

            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: Colors.white
                      .withValues(
                    alpha: 0.80,
                  ),
                ),

                const SizedBox(
                  width: 8,
                ),

                Text(
                  formatDate(
                    createdAt,
                  ),
                  style: TextStyle(
                    color: Colors.white
                        .withValues(
                      alpha: 0.85,
                    ),
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 28,
            ),

            //////////////////////////////////////////////////
            // TOTAL
            //////////////////////////////////////////////////

            Text(
              'Transaction Value',
              style: TextStyle(
                color: Colors.white
                    .withValues(
                  alpha: 0.80,
                ),
                fontSize: 13,
              ),
            ),

            const SizedBox(
              height: 6,
            ),

            Text(
              '$currencySymbol ${formatMoney(total)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight:
                    FontWeight.w900,
              ),
            ),

            //////////////////////////////////////////////////
            // BALANCE
            //////////////////////////////////////////////////

            if (balance > 0) ...[
              const SizedBox(
                height: 14,
              ),

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration:
                    BoxDecoration(
                  color: Colors.orange
                      .withValues(
                    alpha: 0.18,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                ),
                child: Row(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color:
                          Colors.white,
                      size: 18,
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    Text(
                      'Outstanding Balance: '
                      '$currencySymbol ${formatMoney(balance)}',
                      style:
                          const TextStyle(
                        color:
                            Colors.white,
                        fontWeight:
                            FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(
              height: 22,
            ),

            //////////////////////////////////////////////////
            // SECURITY TAGS
            //////////////////////////////////////////////////

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildTag(
                  Icons.verified_user,
                  'Audit Protected',
                ),

                _buildTag(
                  Icons.inventory_2,
                  'Inventory Synced',
                ),

                _buildTag(
                  Icons.security,
                  'Secure Transaction',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // TAG
  //////////////////////////////////////////////////

  Widget _buildTag(
    IconData icon,
    String label,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white
            .withValues(
          alpha: 0.12,
        ),
        borderRadius:
            BorderRadius.circular(
          30,
        ),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 14,
          ),

          const SizedBox(
            width: 6,
          ),

          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight:
                  FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}