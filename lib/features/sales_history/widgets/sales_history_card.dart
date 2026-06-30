import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../dashboard/utils/dashboard_constants.dart';
import '../../sales/models/sale_model.dart';

class SalesHistoryCard extends StatelessWidget {
  final SaleModel sale;
  final String currencySymbol;
  final VoidCallback? onTap;

  const SalesHistoryCard({
    super.key,
    required this.sale,
    required this.currencySymbol,
    this.onTap,
  });

  String formatMoney(double value) {
    return NumberFormat('#,##0.00').format(value);
  }

  Color statusColor() {
    if (sale.isRefunded) {
      return DashboardConstants.refundColor;
    }

    if (sale.isVoided) {
      return Colors.red;
    }

    if (sale.isHeld) {
      return Colors.orange;
    }

    if (sale.balance > 0) {
      return DashboardConstants.creditColor;
    }

    return DashboardConstants.profitColor;
  }

  String statusText() {
    if (sale.isRefunded) return 'REFUNDED';
    if (sale.isVoided) return 'VOIDED';
    if (sale.isHeld) return 'HELD';
    if (sale.balance > 0) return 'CREDIT';

    return 'COMPLETED';
  }

  Widget buildChip({
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = statusColor();

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(
                      color:
                          color.withValues(alpha: 0.12),
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.receipt_long,
                      color: color,
                      size: 32,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Receipt #${sale.receiptNumber}',
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style:
                              const TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          DateFormat(
                            'dd MMM yyyy • hh:mm a',
                          ).format(
                            sale.createdAt,
                          ),
                          style: TextStyle(
                            color:
                                Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Text(
                '$currencySymbol ${formatMoney(sale.total)}',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight:
                      FontWeight.bold,
                  color: color,
                ),
              ),

              if (sale.customerName.trim().isNotEmpty)
                Padding(
                  padding:
                      const EdgeInsets.only(
                    top: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          sale.customerName,
                          overflow:
                              TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  buildChip(
                    label: statusText(),
                    color: color,
                  ),

                  buildChip(
                    label: sale.paymentMethod
                        .toUpperCase(),
                    color: AppColors.primary,
                  ),

                  if (sale.balance > 0)
                    buildChip(
                      label:
                          'Debt: $currencySymbol ${formatMoney(sale.balance)}',
                      color:
                          DashboardConstants.creditColor,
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