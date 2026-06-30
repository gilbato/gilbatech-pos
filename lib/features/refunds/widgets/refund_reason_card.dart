import 'package:flutter/material.dart';

class RefundReasonCard extends StatelessWidget {
  final TextEditingController controller;

  const RefundReasonCard({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Row(
              children: [

                Icon(
                  Icons.edit_note,
                ),

                SizedBox(width: 10),

                Text(
                  'Refund Reason',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            TextField(
              controller: controller,
              maxLines: 4,
              maxLength: 150,
              decoration:
                  const InputDecoration(
                hintText:
                    'Enter refund reason...',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'This reason will appear on the refund receipt and audit log.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}