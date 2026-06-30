
import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../models/receipt_model.dart';

class ReceiptTotalCard extends StatefulWidget {
  final ReceiptModel receipt;

  const ReceiptTotalCard({
    super.key,
    required this.receipt,
  });

  @override
  State<ReceiptTotalCard> createState() =>
      _ReceiptTotalCardState();
}

class _ReceiptTotalCardState
    extends State<ReceiptTotalCard> {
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

  String money(
    double amount,
  ) {
    return '$currency ${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final receipt =
        widget.receipt;

    final double subtotal =
        receipt.subtotal;

    final double tax =
        receipt.tax;

    final double discount =
        receipt.discount;

    final double total =
        receipt.total;

    final double amountPaid =
        receipt.amountPaid;

    final double balance =
        receipt.balance > 0
            ? receipt.balance
            : 0;

    final double change =
        receipt.change;

    final bool isCredit =
        balance > 0;

    final double paymentProgress =
        total <= 0
            ? 1
            : (amountPaid / total)
                .clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(
        22,
      ),
      decoration: BoxDecoration(
        gradient:
            const LinearGradient(
          begin:
              Alignment.topLeft,
          end: Alignment
              .bottomRight,
          colors: [
            Color(0xFF1565C0),
            Color(0xFF42A5F5),
          ],
        ),
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        boxShadow: const [
          BoxShadow(
            color:
                Colors.black26,
            blurRadius: 12,
            offset: Offset(
              0,
              4,
            ),
          ),
        ],
      ),
      child: Column(
        children: [

          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          const Row(
            children: [
              Icon(
                Icons.receipt_long,
                color:
                    Colors.white,
              ),
              SizedBox(width: 10),
              Text(
                'PAYMENT SUMMARY',
                style: TextStyle(
                  color:
                      Colors.white,
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 20,
          ),

          //////////////////////////////////////////////////
          // FINANCIAL SUMMARY
          //////////////////////////////////////////////////

          _summaryRow(
            'Subtotal',
            money(subtotal),
          ),

          _summaryRow(
            'Tax',
            money(tax),
          ),

          _summaryRow(
            'Discount',
            money(discount),
          ),

          const Divider(
            color:
                Colors.white54,
            height: 30,
          ),

          _summaryRow(
            'GRAND TOTAL',
            money(total),
            isBold: true,
            fontSize: 18,
          ),

          const SizedBox(
            height: 10,
          ),

          //////////////////////////////////////////////////
          // PAYMENT DETAILS
          //////////////////////////////////////////////////

          if (amountPaid > 0)
            _summaryRow(
              'Amount Paid',
              money(amountPaid),
              valueColor:
                  Colors.greenAccent,
            ),

          if (balance > 0)
            _summaryRow(
              'Balance Due',
              money(balance),
              valueColor:
                  Colors.orangeAccent,
            ),

          if (change > 0)
            _summaryRow(
              'Change',
              money(change),
              valueColor:
                  Colors.lightGreenAccent,
            ),

          const SizedBox(
            height: 16,
          ),

          //////////////////////////////////////////////////
          // PAYMENT PROGRESS
          //////////////////////////////////////////////////

          Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              Row(
                children: [
                  const Text(
                    'Payment Progress',
                    style:
                        TextStyle(
                      color: Colors
                          .white70,
                      fontWeight:
                          FontWeight
                              .w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(paymentProgress * 100).toStringAsFixed(0)}%',
                    style:
                        const TextStyle(
                      color: Colors
                          .white,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 8,
              ),

              ClipRRect(
                borderRadius:
                    BorderRadius
                        .circular(
                  20,
                ),
                child:
                    LinearProgressIndicator(
                  value:
                      paymentProgress,
                  minHeight: 8,
                  backgroundColor:
                      Colors.white24,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 20,
          ),

          //////////////////////////////////////////////////
          // STATUS PANEL
          //////////////////////////////////////////////////

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
            decoration:
                BoxDecoration(
              color: isCredit
                  ? Colors.orange
                  : Colors.green,
              borderRadius:
                  BorderRadius
                      .circular(
                30,
              ),
            ),
            child: Row(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Icon(
                  isCredit
                      ? Icons
                          .pending_actions
                      : Icons
                          .check_circle,
                  color:
                      Colors.white,
                  size: 18,
                ),

                const SizedBox(
                  width: 8,
                ),

                Text(
                  isCredit
                      ? 'CREDIT SALE'
                      : 'PAID IN FULL',
                  style:
                      const TextStyle(
                    color:
                        Colors.white,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          Text(
            isCredit
                ? 'Customer still has an outstanding balance.'
                : 'Transaction completed successfully.',
            textAlign:
                TextAlign.center,
            style:
                const TextStyle(
              color:
                  Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    bool isBold = false,
    double fontSize = 15,
    Color valueColor =
        Colors.white,
  }) {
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
              style: TextStyle(
                color:
                    Colors.white,
                fontSize:
                    fontSize,
                fontWeight: isBold
                    ? FontWeight.bold
                    : FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color:
                  valueColor,
              fontSize:
                  fontSize,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

