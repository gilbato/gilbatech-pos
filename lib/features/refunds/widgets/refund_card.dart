import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../shared/utils/currency_helper.dart';

import '../../dashboard/utils/dashboard_constants.dart';
import '../enums/refund_status.dart';
import '../models/refund_model.dart';

class RefundCard extends StatefulWidget {
  final RefundModel refund;
  final VoidCallback? onTap;

  const RefundCard({
    super.key,
    required this.refund,
    this.onTap,
  });

  @override
  State<RefundCard> createState() => _RefundCardState();
}

class _RefundCardState extends State<RefundCard> {
  bool isHovered = false;

  RefundStatus get status => widget.refund.status;

  String get statusText => status.name.toUpperCase();

  Color get statusColor {
    switch (status) {
      case RefundStatus.completed:
        return DashboardConstants.successColor;

      case RefundStatus.pending:
        return DashboardConstants.warningColor;

      case RefundStatus.failed:
        return DashboardConstants.dangerColor;

      case RefundStatus.processing:
        return DashboardConstants.primaryColor;

      case RefundStatus.cancelled:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case RefundStatus.completed:
        return Icons.check_circle_rounded;

      case RefundStatus.pending:
        return Icons.pending_actions_rounded;

      case RefundStatus.failed:
        return Icons.error_outline_rounded;

      case RefundStatus.processing:
        return Icons.sync_rounded;

      case RefundStatus.cancelled:
        return Icons.block_rounded;
    }
  }

  String safeText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Unknown';
    }
    return value.trim();
  }

  String formatMoney(double value) {
    try {
      return NumberFormat("#,##0.00").format(value);
    } catch (_) {
      return "0.00";
    }
  }

  String get formattedDate {
    try {
      return DateFormat(
        'dd MMM yyyy • hh:mm a',
      ).format(widget.refund.createdAt);
    } catch (_) {
      return 'Invalid date';
    }
  }

  Widget buildChip({
    required String text,
    required Color color,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => isHovered = true);
      },
      onExit: (_) {
        setState(() => isHovered = false);
      },
      child: AnimatedContainer(
        duration:
            DashboardConstants.hoverAnimationDuration,
        margin: const EdgeInsets.only(
          bottom: 16,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(28),

          border: Border.all(
            color: isHovered
                ? statusColor.withValues(
                    alpha: 0.2,
                  )
                : DashboardConstants.borderColor,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isHovered
                    ? 0.08
                    : 0.04,
              ),
              blurRadius:
                  isHovered ? 18 : 10,
              offset: Offset(
                0,
                isHovered ? 8 : 4,
              ),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius:
                BorderRadius.circular(28),
            onTap: widget.onTap,
            child: Padding(
              padding:
                  const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  //////////////////////////////////////////////////
// HEADER
//////////////////////////////////////////////////

Container(
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: Colors.grey.shade50,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: Colors.grey.shade300,
    ),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      //////////////////////////////////////////////////
      // REFUND ICON
      //////////////////////////////////////////////////

      CircleAvatar(
        radius: 30,
        backgroundColor:
            statusColor.withValues(alpha: 0.12),
        child: Icon(
          Icons.undo_rounded,
          color: statusColor,
          size: 30,
        ),
      ),

      const SizedBox(width: 18),

      //////////////////////////////////////////////////
      // DETAILS
      //////////////////////////////////////////////////

      Expanded(
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            Text(
              safeText(
                widget.refund.refundNumber,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Row(
              children: [

                const Icon(
                  Icons.receipt_long_outlined,
                  size: 16,
                  color: Colors.grey,
                ),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    safeText(
                      widget.refund.receiptNumber,
                    ),
                    style: TextStyle(
                      color:
                          Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Row(
              children: [

                const Icon(
                  Icons.schedule,
                  size: 16,
                  color: Colors.grey,
                ),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    formattedDate,
                    style: TextStyle(
                      color:
                          Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      const SizedBox(width: 18),

      //////////////////////////////////////////////////
      // REFUND TOTAL
      //////////////////////////////////////////////////

      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color:
              statusColor.withValues(alpha: 0.08),
          borderRadius:
              BorderRadius.circular(16),
          border: Border.all(
            color:
                statusColor.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [

            const Text(
              'Refund Total',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight:
                    FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            FutureBuilder<String>(
              future: CurrencyHelper.money(
                widget.refund.refundAmount,
              ),
              builder: (_, snapshot) {
                return Text(
                  snapshot.data ?? "...",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                    color: statusColor,
                  ),
                );
              },
            ),

            const SizedBox(height: 6),

            Row(
              mainAxisSize: MainAxisSize.min,
              children: [

                const Icon(
                  Icons.inventory_2_outlined,
                  size: 14,
                  color: Colors.grey,
                ),

                const SizedBox(width: 4),

                Text(
                  '${widget.refund.refundedItems.length} item${widget.refund.refundedItems.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    color:
                        Colors.grey.shade700,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  ),
),

const SizedBox(height: 24),

                  //////////////////////////////////
                  // CUSTOMER
                  //////////////////////////////////

                  if (safeText(
                          widget.refund.customerName,
                        ) !=
                      "Unknown")
                    Text(
                      "Customer: ${safeText(widget.refund.customerName)}",
                    ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    "Cashier: ${safeText(widget.refund.cashierName)}",
                  ),

                  if (widget.refund.reason
                      .trim()
                      .isNotEmpty) ...[
                    const SizedBox(
                      height: 16,
                    ),

//////////////////////////////////////////////////
// REFUND REASON
//////////////////////////////////////////////////

Container(
  width: double.infinity,
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.orange.shade50,
    borderRadius:
        BorderRadius.circular(16),
    border: Border.all(
      color: Colors.orange.shade200,
    ),
  ),
  child: Row(
    crossAxisAlignment:
        CrossAxisAlignment.start,
    children: [

    CircleAvatar(
  radius: 22,
  backgroundColor:
      Colors.orange.shade100,
  child: const Icon(
    Icons.description_outlined,
    color: Colors.orange,
    size: 22,
  ),
),

      const SizedBox(width: 14),

      Expanded(
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Text(
              'Refund Reason',
              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              widget.refund.reason,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color:
                    Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
),

const SizedBox(height: 20),

const Divider(
  height: 32,
),

const SizedBox(height: 6),
                  //////////////////////////////////
                  // TAGS
                  //////////////////////////////////

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [

                      buildChip(
                        text: statusText,
                        color: statusColor,
                        icon: statusIcon,
                      ),

                      if (widget
                          .refund
                          .inventoryRestored)
                        buildChip(
                          text:
                              "INVENTORY RESTORED",
                          color:
                              DashboardConstants
                                  .inventoryColor,
                        ),

                      if (widget
                          .refund
                          .approved)
                        buildChip(
                          text:
                              "APPROVED",
                          color:
                              DashboardConstants
                                  .successColor,
                        ),

                      if (widget
                          .refund
                          .recoveryRequired)
                        buildChip(
                          text:
                              "RECOVERY REQUIRED",
                          color:
                              DashboardConstants
                                  .warningColor,
                        ),

                      if (widget
                          .refund
                          .auditLogged)
                        buildChip(
                          text:
                              "AUDIT LOGGED",
                          color:
                              DashboardConstants
                                  .primaryColor,
                        ),
                    ],
                  ),
                ],
                 ], 
              ),
            ),
          ),
        ),
      ),
    );
  }
}