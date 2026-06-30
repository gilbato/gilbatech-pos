import 'package:flutter/material.dart';

import '../../dashboard/utils/dashboard_constants.dart';

class SaleStatusChip extends StatelessWidget {
  final bool isRefunded;
  final bool isVoided;
  final bool isHeld;
  final double balance;

  const SaleStatusChip({
    super.key,
    required this.isRefunded,
    required this.isVoided,
    required this.isHeld,
    required this.balance,
  });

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

    if (isHeld) {
      return DashboardConstants.warningColor;
    }

    if (balance > 0) {
      return DashboardConstants.creditColor;
    }

    return DashboardConstants.successColor;
  }

  //////////////////////////////////////////////////
  // STATUS TEXT
  //////////////////////////////////////////////////

  String get statusText {
    if (isRefunded) {
      return 'REFUNDED';
    }

    if (isVoided) {
      return 'VOIDED';
    }

    if (isHeld) {
      return 'HELD';
    }

    if (balance > 0) {
      return 'CREDIT';
    }

    return 'COMPLETED';
  }

  //////////////////////////////////////////////////
  // STATUS ICON
  //////////////////////////////////////////////////

  IconData get statusIcon {
    if (isRefunded) {
      return Icons.undo_rounded;
    }

    if (isVoided) {
      return Icons.block_rounded;
    }

    if (isHeld) {
      return Icons.pause_circle_rounded;
    }

    if (balance > 0) {
      return Icons.account_balance_wallet_rounded;
    }

    return Icons.check_circle_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha:0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon,
            size: 18,
            color: statusColor,
          ),

          const SizedBox(width: 8),

          Text(
            statusText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }
}