import 'package:flutter/material.dart';

class RefundOptionsCard extends StatelessWidget {
  final bool restoreInventory;
  final bool reverseCustomerCredit;

  final ValueChanged<bool>
      onRestoreInventoryChanged;

  final ValueChanged<bool>
      onReverseCustomerCreditChanged;

  const RefundOptionsCard({
    super.key,
    required this.restoreInventory,
    required this.reverseCustomerCredit,
    required this.onRestoreInventoryChanged,
    required this.onReverseCustomerCreditChanged,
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
                  Icons.settings,
                ),

                SizedBox(width: 10),

                Text(
                  'Refund Options',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            SwitchListTile(
              contentPadding:
                  EdgeInsets.zero,
              value:
                  restoreInventory,
              title: const Text(
                'Restore Inventory',
              ),
              subtitle: const Text(
                'Return refunded items back to stock.',
              ),
              onChanged:
                  onRestoreInventoryChanged,
            ),

            const Divider(),

            SwitchListTile(
              contentPadding:
                  EdgeInsets.zero,
              value:
                  reverseCustomerCredit,
              title: const Text(
                'Reverse Customer Credit',
              ),
              subtitle: const Text(
                'Reduce the customer outstanding balance.',
              ),
              onChanged:
                  onReverseCustomerCreditChanged,
            ),
          ],
        ),
      ),
    );
  }
}