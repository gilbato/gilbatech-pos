import 'package:flutter/material.dart';

import '../../sales/models/sale_model.dart';

class RefundSaleHeader extends StatelessWidget {
  final SaleModel sale;

  const RefundSaleHeader({
    super.key,
    required this.sale,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          Row(
            children: [

              CircleAvatar(
                backgroundColor:
                    theme.colorScheme.primary,
                child: Icon(
                  Icons.receipt_long,
                  color: theme.colorScheme.onPrimary,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Text(
                      'Refund Receipt',
                      style: theme
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontWeight:
                                FontWeight.bold,
                          ),
                    ),

                    Text(
                      sale.receiptNumber,
                      style: theme
                          .textTheme
                          .bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // CUSTOMER
          //////////////////////////////////////////////////

          _infoRow(
            Icons.person,
            'Customer',
            sale.customerName.isEmpty
                ? 'Walk-in Customer'
                : sale.customerName,
          ),

          _infoRow(
            Icons.phone,
            'Phone',
            sale.customerPhone.isEmpty
                ? '-'
                : sale.customerPhone,
          ),

          _infoRow(
            Icons.calendar_today,
            'Date',
            sale.createdAt.toString(),
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // KPIs
          //////////////////////////////////////////////////

          Row(
            children: [

              Expanded(
                child: _kpiCard(
                  context,
                  'Sale Total',
                  sale.total
                      .toStringAsFixed(2),
                  Icons.payments,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _kpiCard(
                  context,
                  'Balance',
                  sale.balance
                      .toStringAsFixed(2),
                  Icons.account_balance_wallet,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // STATUS
          //////////////////////////////////////////////////

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [

              _statusChip(
                'Refunded',
                sale.isRefunded,
              ),

              _statusChip(
                'Voided',
                sale.isVoided,
              ),

              _statusChip(
                'Credit Sale',
                sale.balance > 0,
              ),
            ],
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // INFO ROW
  //////////////////////////////////////////////////

  Widget _infoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 5,
      ),
      child: Row(
        children: [

          Icon(
            icon,
            size: 18,
          ),

          const SizedBox(width: 10),

          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // KPI
  //////////////////////////////////////////////////

  Widget _kpiCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surface,
        borderRadius:
            BorderRadius.circular(14),
      ),
      child: Column(
        children: [

          Icon(icon),

          const SizedBox(height: 8),

          Text(
            value,
            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // STATUS CHIP
  //////////////////////////////////////////////////

  Widget _statusChip(
    String title,
    bool active,
  ) {
    return Chip(
      avatar: Icon(
        active
            ? Icons.check_circle
            : Icons.cancel,
        size: 18,
        color: active
            ? Colors.green
            : Colors.red,
      ),
      label: Text(title),
    );
  }
}