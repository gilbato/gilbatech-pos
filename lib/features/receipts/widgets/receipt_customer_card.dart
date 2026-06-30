
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/receipt_model.dart';

class ReceiptCustomerCard extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptCustomerCard({
    super.key,
    required this.receipt,
  });

  bool get _isWalkInCustomer =>
      receipt.customerName.trim().isEmpty ||
      receipt.customerName.trim() ==
          'Walk-in Customer';

  @override
  Widget build(BuildContext context) {
    final bool isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final String customerName =
        _isWalkInCustomer
            ? 'Walk-in Customer'
            : receipt.customerName.trim();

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
        padding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 22,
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
                  padding:
                      const EdgeInsets.all(
                    10,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        Colors.blue.shade50,
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),
                  child: Icon(
                    Icons.person,
                    color:
                        Colors.blue.shade700,
                  ),
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: Text(
                    'CUSTOMER INFORMATION',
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

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        _isWalkInCustomer
                            ? Colors.grey
                                .withValues(
                                alpha: 0.15,
                              )
                            : Colors.green
                                .withValues(
                                alpha: 0.15,
                              ),
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),
                  child: Text(
                    _isWalkInCustomer
                        ? 'WALK-IN'
                        : 'REGISTERED',
                    style: TextStyle(
                      color:
                          _isWalkInCustomer
                              ? Colors.grey
                                  .shade700
                              : Colors.green
                                  .shade700,
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Divider(
              color: Colors.grey.shade300,
            ),

            const SizedBox(height: 16),

            //////////////////////////////////////////////////
            // CUSTOMER NAME
            //////////////////////////////////////////////////

            _buildInfoRow(
              icon:
                  Icons.badge_outlined,
              label: 'Customer',
              value: customerName,
            ),

            //////////////////////////////////////////////////
            // PHONE
            //////////////////////////////////////////////////

            if (receipt.customerPhone != null &&
                receipt.customerPhone!
                    .trim()
                    .isNotEmpty) ...[
              const SizedBox(
                height: 14,
              ),

              _buildInfoRow(
                icon: Icons.phone,
                label: 'Phone',
                value:
                    receipt.customerPhone!,
              ),
            ],

            //////////////////////////////////////////////////
            // CUSTOMER TYPE
            //////////////////////////////////////////////////

            const SizedBox(height: 14),

            _buildInfoRow(
              icon: Icons.people,
              label: 'Type',
              value: _isWalkInCustomer
                  ? 'Walk-in Customer'
                  : 'Registered Customer',
            ),

            //////////////////////////////////////////////////
            // CREDIT DETAILS
            //////////////////////////////////////////////////

            if (receipt.isCreditSale) ...[
              const SizedBox(height: 20),

              Divider(
                color:
                    Colors.grey.shade300,
              ),

              const SizedBox(height: 16),

              _buildInfoRow(
                icon:
                    Icons.account_balance_wallet,
                label:
                    'Credit',
                value:
                    'Outstanding',
                valueColor:
                    Colors.orange,
              ),

              if (receipt.dueDate !=
                  null) ...[
                const SizedBox(
                  height: 14,
                ),

                _buildInfoRow(
                  icon: Icons.event,
                  label: 'Due Date',
                  value: DateFormat(
                    'dd/MM/yyyy',
                  ).format(
                    receipt.dueDate!,
                  ),
                  valueColor:
                      Colors.orange,
                ),
              ],

              const SizedBox(
                height: 14,
              ),

              _buildInfoRow(
                icon:
                    Icons.warning_amber,
                label:
                    'Status',
                value:
                    'Payment Pending',
                valueColor:
                    Colors.orange,
              ),
            ] else ...[
              const SizedBox(height: 20),

              Divider(
                color:
                    Colors.grey.shade300,
              ),

              const SizedBox(height: 16),

              _buildInfoRow(
                icon:
                    Icons.check_circle,
                label:
                    'Status',
                value:
                    'Paid In Full',
                valueColor:
                    Colors.green,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color:
              Colors.grey.shade600,
        ),

        const SizedBox(width: 12),

        SizedBox(
          width: 95,
          child: Text(
            label,
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            value,
            textAlign:
                TextAlign.right,
            maxLines: 3,
            overflow:
                TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight:
                  FontWeight.bold,
              color:
                  valueColor ??
                  Colors.black87,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

