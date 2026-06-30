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

class PaymentIntelligenceCard extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final String paymentMethod;
  final double total;
  final double balance;
  final double refundedAmount;
  final String currencySymbol;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const PaymentIntelligenceCard({
    super.key,
    required this.paymentMethod,
    required this.total,
    required this.balance,
    required this.refundedAmount,
    required this.currencySymbol,
  });

  //////////////////////////////////////////////////
  // FORMAT MONEY
  //////////////////////////////////////////////////

  String formatMoney(double value) {
    return NumberFormat(
      '#,##0.00',
    ).format(value);
  }

  //////////////////////////////////////////////////
  // PAYMENT METHODS
  //////////////////////////////////////////////////

  List<String> get paymentMethods {
    return paymentMethod
        .split(',')
        .map(
          (e) => e.trim(),
        )
        .where(
          (e) => e.isNotEmpty,
        )
        .toList();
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
                            .successColor
                            .withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),

                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    color:
                        DashboardConstants
                            .successColor,
                  ),
                ),

                const SizedBox(
                  width: 16,
                ),

                const Expanded(
                  child: Text(
                    'Payment Intelligence',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // PAYMENT CHANNELS
            //////////////////////////////////////////////////

            const Text(
              'Payment Channels',
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  paymentMethods.isEmpty
                      ? [
                          _paymentChip(
                            'UNKNOWN',
                          ),
                        ]
                      : paymentMethods
                          .map(
                            _paymentChip,
                          )
                          .toList(),
            ),

            const SizedBox(
              height: 22,
            ),

            //////////////////////////////////////////////////
            // FINANCIAL DETAILS
            //////////////////////////////////////////////////

            _buildInfoRow(
              label:
                  'Transaction Total',
              value:
                  '$currencySymbol ${formatMoney(total)}',
              icon:
                  Icons.price_check_rounded,
              valueColor:
                  DashboardConstants
                      .successColor,
            ),

            _buildInfoRow(
              label:
                  'Outstanding Balance',
              value:
                  '$currencySymbol ${formatMoney(balance)}',
              icon: Icons
                  .account_balance_wallet_rounded,
              valueColor:
                  balance > 0
                      ? DashboardConstants
                          .creditColor
                      : DashboardConstants
                          .successColor,
            ),

            _buildInfoRow(
              label:
                  'Refund Exposure',
              value:
                  '$currencySymbol ${formatMoney(refundedAmount)}',
              icon:
                  Icons.undo_rounded,
              valueColor:
                  refundedAmount > 0
                      ? DashboardConstants
                          .refundColor
                      : DashboardConstants
                          .successColor,
            ),

            const SizedBox(
              height: 12,
            ),

            //////////////////////////////////////////////////
            // FINANCIAL HEALTH
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(
                16,
              ),

              decoration:
                  BoxDecoration(
                color: balance > 0
                    ? DashboardConstants
                        .creditColor
                        .withValues(
                        alpha: 0.08,
                      )
                    : DashboardConstants
                        .successColor
                        .withValues(
                        alpha: 0.08,
                      ),

                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),

              child: Row(
                children: [
                  Icon(
                    balance > 0
                        ? Icons
                            .warning_amber_rounded
                        : Icons
                            .verified_rounded,

                    color: balance > 0
                        ? DashboardConstants
                            .creditColor
                        : DashboardConstants
                            .successColor,
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child: Text(
                      balance > 0
                          ? 'Outstanding customer debt detected'
                          : 'Transaction fully settled',

                      style:
                          TextStyle(
                        fontWeight:
                            FontWeight.w700,

                        color: balance > 0
                            ? DashboardConstants
                                .creditColor
                            : DashboardConstants
                                .successColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 18,
            ),

            //////////////////////////////////////////////////
            // SECURITY TAGS
            //////////////////////////////////////////////////

            Wrap(
              spacing: 10,
              runSpacing: 10,

              children: [
                _securityTag(
                  'Transaction Safe',
                  DashboardConstants
                      .successColor,
                ),

                _securityTag(
                  'Audit Protected',
                  AppColors.primary,
                ),

                _securityTag(
                  'Financial Traceable',
                  DashboardConstants
                      .creditColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // PAYMENT CHIP
  //////////////////////////////////////////////////

  Widget _paymentChip(
    String label,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),

      decoration: BoxDecoration(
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
        label.toUpperCase(),

        style: TextStyle(
          color:
              AppColors.primary,
          fontWeight:
              FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // INFO ROW
  //////////////////////////////////////////////////

  Widget _buildInfoRow({
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 18,
      ),

      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration:
                BoxDecoration(
              color:
                  DashboardConstants
                      .backgroundColor,

              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),

            child: Icon(
              icon,
              size: 20,
              color:
                  DashboardConstants
                      .secondaryColor,
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w600,
                    color: Colors
                        .grey
                        .shade600,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        valueColor ??
                            DashboardConstants
                                .secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // SECURITY CHIP
  //////////////////////////////////////////////////

  Widget _securityTag(
    String label,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),

      decoration: BoxDecoration(
        color:
            color.withValues(
          alpha: 0.10,
        ),

        borderRadius:
            BorderRadius.circular(
          30,
        ),
      ),

      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight:
              FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}