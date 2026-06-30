import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/receipt_model.dart';

class ReceiptInfoCard extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptInfoCard({
    super.key,
    required this.receipt,
  });

  bool get isPaid => receipt.balance <= 0;

  String get statusText =>
      isPaid ? 'PAID' : 'CREDIT SALE';

  Color get statusColor =>
      isPaid ? Colors.green : Colors.orange;

  @override
  Widget build(BuildContext context) {
    final bool isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF2A2A2A)
            : Colors.white,
        borderRadius:
            BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.08,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            //////////////////////////////////////////////////
            // HEADER
            //////////////////////////////////////////////////

            Row(
              children: [
                Icon(
                  Icons.receipt_long,
                  color: Colors.blue.shade600,
                  size: 28,
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: Text(
                    'RECEIPT INFORMATION',
                    overflow:
                        TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _buildInfoRow(
              icon:
                  Icons.confirmation_number,
              title: 'Receipt No',
              value: receipt.receiptNo,
            ),

            _divider(),

            _buildInfoRow(
              icon:
                  Icons.calendar_today,
              title: 'Date',
              value: DateFormat(
                'dd/MM/yyyy HH:mm',
              ).format(
                receipt.createdAt,
              ),
            ),

            _divider(),

            _buildInfoRow(
              icon: Icons.person,
              title: 'Cashier',
              value: receipt.cashier,
            ),

            _divider(),

            _buildInfoRow(
              icon:
                  Icons.shopping_cart,
              title: 'Items',
              value:
                  receipt.itemCount
                      .toString(),
            ),

            _divider(),

            _buildInfoRow(
              icon:
                  Icons.inventory_2,
              title: 'Quantity',
              value: receipt
                  .totalQuantity
                  .toStringAsFixed(0),
            ),

            _divider(),

            _buildInfoRow(
              icon: Icons.payments,
              title: 'Payment',
              value:
                  receipt.paymentMethod,
            ),

            if (receipt.isCreditSale &&
                receipt.dueDate != null) ...[
              _divider(),

              _buildInfoRow(
                icon: Icons.event,
                title: 'Due Date',
                value: DateFormat(
                  'dd/MM/yyyy',
                ).format(
                  receipt.dueDate!,
                ),
              ),
            ],

            _divider(),

            //////////////////////////////////////////////////
            // STATUS
            //////////////////////////////////////////////////

            Row(
              children: [
                Icon(
                  isPaid
                      ? Icons.check_circle
                      : Icons.pending,
                  color: statusColor,
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: Text(
                    'Status',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ),

                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration:
                        BoxDecoration(
                      color: statusColor
                          .withValues(
                        alpha: 0.15,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        24,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color:
                              statusColor,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Divider(
        color: Colors.grey.shade300,
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 22,
            color: Colors.blue,
          ),

          const SizedBox(width: 12),

          SizedBox(
            width: 95,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Align(
              alignment:
                  Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment:
                    Alignment.centerRight,
                child: Text(
                  value,
                  textAlign:
                      TextAlign.right,
                  maxLines: 2,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}