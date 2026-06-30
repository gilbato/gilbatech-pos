import 'package:flutter/material.dart';

class DiscountSection extends StatelessWidget {
  final TextEditingController controller;

  final VoidCallback onApply;

  const DiscountSection({
    super.key,
    required this.controller,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: controller,
          keyboardType:
              TextInputType.number,

          decoration:
              const InputDecoration(
            labelText:
                'Discount %',
            prefixIcon:
                Icon(Icons.discount),
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onApply,
            child: const Text(
              'Apply Discount',
            ),
          ),
        ),
      ],
    );
  }
}