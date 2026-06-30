import 'package:flutter/material.dart';

class RefundReasonDialog extends StatefulWidget {
  const RefundReasonDialog({
    super.key,
  });

  @override
  State<RefundReasonDialog> createState() =>
      _RefundReasonDialogState();
}

class _RefundReasonDialogState
    extends State<RefundReasonDialog> {

  final controller =
      TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Refund Reason',
      ),

      content: TextField(
        controller: controller,
        maxLines: 4,
        maxLength: 150,
        decoration:
            const InputDecoration(
          hintText:
              'Enter refund reason',
          border:
              OutlineInputBorder(),
        ),
      ),

      actions: [

        TextButton(
          onPressed: () =>
              Navigator.pop(
            context,
          ),
          child: const Text(
            'Cancel',
          ),
        ),

        FilledButton(
          onPressed: () {

            Navigator.pop(
              context,
              controller.text.trim(),
            );

          },
          child: const Text(
            'Continue',
          ),
        ),
      ],
    );
  }
}