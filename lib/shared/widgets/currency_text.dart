import 'package:flutter/material.dart';
import '../utils/currency_helper.dart';

class CurrencyText extends StatelessWidget {
  final double amount;
  final TextStyle? style;

  const CurrencyText({
    super.key,
    required this.amount,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: CurrencyHelper.money(amount),
      builder: (context, snapshot) {
        return Text(
          snapshot.data ?? '0',
          style: style,
        );
      },
    );
  }
}