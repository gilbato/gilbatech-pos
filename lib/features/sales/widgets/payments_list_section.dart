import 'package:flutter/material.dart';

import '../models/payment_model.dart';

class PaymentsListSection
    extends StatelessWidget {
  final List<PaymentModel>
      payments;

  final String Function(double)
      money;

  const PaymentsListSection({
    super.key,
    required this.payments,
    required this.money,
  });

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return const SizedBox();
    }

    return Container(
      padding:
          const EdgeInsets.all(12),
      child: Column(
        children: payments
            .map(
              (payment) =>
                  ListTile(
                leading:
                    const Icon(
                  Icons.payments,
                ),
                title: Text(
                  payment.displayName,
                ),
                trailing: Text(
                  money(
                    payment.amount,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}