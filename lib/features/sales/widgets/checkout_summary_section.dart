import 'package:flutter/material.dart';

class CheckoutSummarySection extends StatelessWidget {
  final String subtotal;
  final String discount;
  final String tax;
  final String total;
  final String paid;
  final String remaining;
  final String change;

  const CheckoutSummarySection({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.paid,
    required this.remaining,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.grey.shade100,

        borderRadius:
            BorderRadius.circular(12),

        border: Border.all(
          color: Colors.grey.shade300,
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 6,
            offset: const Offset(
              0,
              2,
            ),
          ),
        ],
      ),

      child: Column(
        children: [
          //////////////////////////////////////////////////
          // SALES SUMMARY
          //////////////////////////////////////////////////

          _row(
            'SUBTOTAL',
            subtotal,
          ),

          _row(
            'DISCOUNT',
            discount,
          ),

          _row(
            'VAT',
            tax,
          ),

          const Padding(
            padding: EdgeInsets.symmetric(
              vertical: 10,
            ),
            child: Divider(
              thickness: 1,
            ),
          ),

          //////////////////////////////////////////////////
          // TOTAL
          //////////////////////////////////////////////////

          _row(
            'TOTAL',
            total,
            bold: true,
            valueColor: Colors.blue,
          ),

          const SizedBox(
            height: 6,
          ),

          //////////////////////////////////////////////////
          // PAYMENTS
          //////////////////////////////////////////////////

          _row(
            'PAID',
            paid,
          ),

          _row(
            'BALANCE',
            remaining,
          ),

          _row(
            'CHANGE',
            change,
            valueColor:
                change != '0.00'
                    ? Colors.green
                    : null,
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // SUMMARY ROW
  //////////////////////////////////////////////////

  Widget _row(
    String title,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 6,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center,

        children: [
          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          Expanded(
            flex: 4,

            child: Text(
              title,

              style: TextStyle(
                fontSize:
                    bold ? 16 : 15,

                fontWeight:
                    bold
                        ? FontWeight.bold
                        : FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          //////////////////////////////////////////////////
          // VALUE
          //////////////////////////////////////////////////

          Expanded(
            flex: 6,

            child: Align(
              alignment:
                  Alignment.centerRight,

              child: FittedBox(
                fit: BoxFit.scaleDown,

                alignment:
                    Alignment.centerRight,

                child: Text(
                  value,

                  maxLines: 1,

                  softWrap: false,

                  overflow:
                      TextOverflow.visible,

                  textAlign:
                      TextAlign.right,

                  style: TextStyle(
                    fontSize:
                        bold ? 17 : 15,

                    fontWeight:
                        bold
                            ? FontWeight.bold
                            : FontWeight.w700,

                    color:
                        valueColor,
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