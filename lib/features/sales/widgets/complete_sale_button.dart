import 'package:flutter/material.dart';

class CompleteSaleButton
    extends StatelessWidget {
  final bool loading;

  final VoidCallback onPressed;

  const CompleteSaleButton({
    super.key,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed:
            loading
                ? null
                : onPressed,

        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child:
                    CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'COMPLETE SALE',
              ),
      ),
    );
  }
}