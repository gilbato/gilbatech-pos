
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../settings/services/settings_service.dart';
import '../models/receipt_model.dart';

class ReceiptPaymentCard extends StatefulWidget {
  final ReceiptModel receipt;

  const ReceiptPaymentCard({
    super.key,
    required this.receipt,
  });

  @override
  State<ReceiptPaymentCard> createState() =>
      _ReceiptPaymentCardState();
}

class _ReceiptPaymentCardState
    extends State<ReceiptPaymentCard> {
  String currency = '';

  @override
  void initState() {
    super.initState();
    _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    try {
      final settings =
          await SettingsService
              .getCurrencySettings();

      if (!mounted) return;

      setState(() {
        currency =
            settings['currencySymbol']
                    ?.toString() ??
                'TSh';
      });
    } catch (_) {}
  }

  String money(double value) {
    return '$currency ${NumberFormat('#,##0.00').format(value)}';
  }

  @override
  Widget build(BuildContext context) {
    final receipt = widget.receipt;

    final bool isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final cashAmount =
        receipt.payments
            .where(
              (p) =>
                  p.method == 'CASH',
            )
            .fold<double>(
              0.0,
              (s, p) =>
                  s + p.amount,
            );

    final mobileAmount =
        receipt.payments
            .where(
              (p) =>
                  p.method ==
                  'MOBILE MONEY',
            )
            .fold<double>(
              0.0,
              (s, p) =>
                  s + p.amount,
            );

    final cardAmount =
        receipt.payments
            .where(
              (p) =>
                  p.method == 'CARD',
            )
            .fold<double>(
              0.0,
              (s, p) =>
                  s + p.amount,
            );

    final bankAmount =
        receipt.payments
            .where(
              (p) =>
                  p.method == 'BANK',
            )
            .fold<double>(
              0.0,
              (s, p) =>
                  s + p.amount,
            );

    final creditAmount =
        receipt.payments
            .where(
              (p) =>
                  p.method ==
                  'CREDIT',
            )
            .fold<double>(
              0.0,
              (s, p) =>
                  s + p.amount,
            );

    final totalPaid =
        cashAmount +
        mobileAmount +
        cardAmount +
        bankAmount;

    final progress =
        receipt.total <= 0
            ? 1.0
            : (totalPaid /
                    receipt.total)
                .clamp(
                  0.0,
                  1.0,
                );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(
                0xFF2A2A2A,
              )
            : Colors.white,
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(
              alpha: 0.08,
            ),
            blurRadius: 12,
            offset:
                const Offset(
              0,
              4,
            ),
          ),
        ],
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(
          20,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'PAYMENT SUMMARY',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            if (cashAmount > 0)
              _paymentRow(
                'Cash',
                money(
                  cashAmount,
                ),
                Colors.green,
              ),

            if (mobileAmount > 0)
              _paymentRow(
                'Mobile Money',
                money(
                  mobileAmount,
                ),
                Colors.orange,
              ),

            if (cardAmount > 0)
              _paymentRow(
                'Card',
                money(
                  cardAmount,
                ),
                Colors.blue,
              ),

            if (bankAmount > 0)
              _paymentRow(
                'Bank Transfer',
                money(
                  bankAmount,
                ),
                Colors.indigo,
              ),

            if (creditAmount > 0)
              _paymentRow(
                'Credit',
                money(
                  creditAmount,
                ),
                Colors.red,
              ),

            const SizedBox(
              height: 10,
            ),

            Divider(
              color:
                  Colors.grey.shade300,
            ),

            const SizedBox(
              height: 10,
            ),

            _summaryRow(
              'TOTAL PAID',
              money(totalPaid),
              valueColor:
                  Colors.green,
            ),

            _summaryRow(
              'GRAND TOTAL',
              money(
                receipt.total,
              ),
            ),

            if (creditAmount > 0)
              _summaryRow(
                'BALANCE',
                money(
                  creditAmount,
                ),
                valueColor:
                    Colors.orange,
              ),

            if (receipt.change >
                0)
              _summaryRow(
                'CHANGE',
                money(
                  receipt.change,
                ),
                valueColor:
                    Colors.blue,
              ),

            const SizedBox(
              height: 16,
            ),

            LinearProgressIndicator(
              minHeight: 10,
              value: progress,
            ),

            const SizedBox(
              height: 8,
            ),

            Align(
              alignment:
                  Alignment
                      .centerRight,
              child: Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentRow(
    String title,
    String value,
    Color color,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    Color valueColor =
        Colors.black,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 5,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

