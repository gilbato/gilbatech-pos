import 'package:flutter/material.dart';

class RefundCustomerCard extends StatelessWidget {
  final String customerName;
  final String customerPhone;
  final bool isCreditSale;
  final double outstandingBalance;

  const RefundCustomerCard({
    super.key,
    required this.customerName,
    required this.customerPhone,
    required this.isCreditSale,
    required this.outstandingBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,

      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(
              'Customer Information',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),

            const SizedBox(height: 15),

            _info(
              'Customer',
              customerName.isEmpty
                  ? 'Walk-in Customer'
                  : customerName,
            ),

            _info(
              'Phone',
              customerPhone.isEmpty
                  ? '-'
                  : customerPhone,
            ),

            _info(
              'Credit Sale',
              isCreditSale
                  ? 'YES'
                  : 'NO',
            ),

            if (isCreditSale)
              _info(
                'Outstanding',
                outstandingBalance
                    .toStringAsFixed(2),
              ),
          ],
        ),
      ),
    );
  }

  Widget _info(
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

          Expanded(
            child: Text(title),
          ),

          Text(
            value,
            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}