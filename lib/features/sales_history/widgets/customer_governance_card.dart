import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../dashboard/utils/dashboard_constants.dart';

class CustomerGovernanceCard extends StatelessWidget {
  //////////////////////////////////////////////////
  /// DATA
  //////////////////////////////////////////////////

  final String customerName;
  final String customerPhone;
  final double creditBalance;
  final String currencySymbol;

  final String customerId;
  final String customerSince;

  final int transactionCount;
  final double lifetimeValue;

  const CustomerGovernanceCard({
    super.key,
    required this.customerName,
    required this.customerPhone,
    required this.creditBalance,
    required this.currencySymbol,
    required this.customerId,
    required this.customerSince,
    required this.transactionCount,
    required this.lifetimeValue,
  });

  //////////////////////////////////////////////////
  /// HELPERS
  //////////////////////////////////////////////////

  String money(double value) {
    return NumberFormat('#,##0.00').format(value);
  }

  String get displayName {
    if (customerName.trim().isEmpty) {
      return 'Walk-in Customer';
    }
    return customerName.trim();
  }

  String get displayPhone {
    if (customerPhone.trim().isEmpty) {
      return 'No Phone Recorded';
    }
    return customerPhone.trim();
  }

  bool get hasCredit => creditBalance > 0;

  //////////////////////////////////////////////////
  /// BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: DashboardConstants.borderColor,
        ),
        boxShadow: DashboardConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //////////////////////////////////////////////////
          /// HEADER
          //////////////////////////////////////////////////

          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: DashboardConstants.creditColor.withValues(
  alpha: 0.10,
),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.groups_rounded,
                  color: DashboardConstants.creditColor,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Text(
                  'Customer Governance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ),

              _statusBadge(
                label: hasCredit ? 'Credit Risk' : 'Healthy',
                color: hasCredit
                    ? DashboardConstants.creditColor
                    : DashboardConstants.successColor,
              ),
            ],
          ),

          const SizedBox(height: 24),

          //////////////////////////////////////////////////
          /// CUSTOMER PROFILE
          //////////////////////////////////////////////////

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: DashboardConstants.backgroundColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor:
                      AppColors.primary.withValues(
  alpha: 0.10,
),
                  child: Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        displayPhone,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          //////////////////////////////////////////////////
          /// CUSTOMER METADATA
          //////////////////////////////////////////////////

          _infoRow(
            icon: Icons.badge_rounded,
            label: 'Customer ID',
            value: customerId,
          ),

          _infoRow(
            icon: Icons.calendar_month_rounded,
            label: 'Customer Since',
            value: customerSince,
          ),

          _infoRow(
            icon: Icons.phone_rounded,
            label: 'Phone Number',
            value: displayPhone,
          ),

          _infoRow(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Credit Balance',
            value:
                '$currencySymbol ${money(creditBalance)}',
            valueColor: hasCredit
                ? DashboardConstants.creditColor
                : DashboardConstants.successColor,
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          /// CUSTOMER ANALYTICS
          //////////////////////////////////////////////////

          Row(
            children: [
              Expanded(
                child: _metricCard(
                  label: 'Transactions',
                  value:
                      transactionCount.toString(),
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _metricCard(
                  label: 'Lifetime Value',
                  value:
                      '$currencySymbol ${money(lifetimeValue)}',
                  color:
                      DashboardConstants.successColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          /// CREDIT HEALTH
          //////////////////////////////////////////////////

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: hasCredit
                  ? DashboardConstants.creditColor
                      .withValues(
                    alpha: 0.08,
                  )
                  : DashboardConstants.successColor
                      .withValues(
                    alpha: 0.08,
                  ),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(
                  hasCredit
                      ? Icons.warning_amber_rounded
                      : Icons.verified_rounded,
                  color: hasCredit
                      ? DashboardConstants.creditColor
                      : DashboardConstants.successColor,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    hasCredit
                        ? 'Customer has outstanding credit obligations requiring monitoring.'
                        : 'Customer account is financially healthy and compliant.',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: hasCredit
                          ? DashboardConstants.creditColor
                          : DashboardConstants.successColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          /// GOVERNANCE TAGS
          //////////////////////////////////////////////////

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _tag(
                'KYC Verified',
                AppColors.primary,
              ),
              _tag(
                'Credit Monitored',
                DashboardConstants.creditColor,
              ),
              _tag(
                'Audit Linked',
                DashboardConstants.successColor,
              ),
              _tag(
                'Customer Ledger',
                DashboardConstants.secondaryColor,
              ),
              _tag(
                'Transaction History',
                Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  /// INFO ROW
  //////////////////////////////////////////////////

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color:
                  DashboardConstants.backgroundColor,
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              size: 20,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: valueColor ??
                        DashboardConstants.secondaryColor,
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
  /// METRIC CARD
  //////////////////////////////////////////////////

  Widget _metricCard({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  /// TAG
  //////////////////////////////////////////////////

  Widget _tag(
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  /// STATUS BADGE
  //////////////////////////////////////////////////

  Widget _statusBadge({
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}