import 'package:flutter/material.dart';

import '../models/payment_model.dart';

class PaymentMethodsSection extends StatelessWidget {
  final PaymentMethod selectedMethod;

  final Function(PaymentMethod) onSelected;

  const PaymentMethodsSection({
    super.key,
    required this.selectedMethod,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _method(
          PaymentMethod.cash,
          Icons.payments,
          'Cash',
        ),

        _method(
          PaymentMethod.mobileMoney,
          Icons.phone_android,
          'Mobile Money',
        ),

        _method(
          PaymentMethod.bank,
          Icons.account_balance,
          'Bank',
        ),

        _method(
          PaymentMethod.card,
          Icons.credit_card,
          'Card',
        ),

        _method(
          PaymentMethod.credit,
          Icons.credit_score,
          'Credit',
        ),
      ],
    );
  }

  Widget _method(
    PaymentMethod method,
    IconData icon,
    String label,
  ) {
    return ChoiceChip(
      selected:
          selectedMethod == method,

      label: Text(label),

      avatar: Icon(icon),

      onSelected: (_) {
        onSelected(method);
      },
    );
  }
}