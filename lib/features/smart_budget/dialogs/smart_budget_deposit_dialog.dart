import 'package:flutter/material.dart';

class SmartBudgetDepositDialog extends StatefulWidget {
  final String customerName;

  const SmartBudgetDepositDialog({
    super.key,
    required this.customerName,
  });

  @override
  State<SmartBudgetDepositDialog> createState() =>
      _SmartBudgetDepositDialogState();
}

class _SmartBudgetDepositDialogState
    extends State<SmartBudgetDepositDialog> {
  final amountController =
      TextEditingController();

  final notesController =
      TextEditingController();

  final referenceController =
      TextEditingController();

  String depositSource = 'Cash';

  bool saving = false;

  @override
  void dispose() {
    amountController.dispose();
    notesController.dispose();
    referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Deposit Budget - ${widget.customerName}',
      ),
      content: SizedBox(
        width: 450,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Deposit Amount',
                  prefixIcon:
                      Icon(Icons.account_balance_wallet),
                ),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: depositSource,
                decoration: const InputDecoration(
                  labelText: 'Deposit Source',
                  prefixIcon:
                      Icon(Icons.payments),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Cash',
                    child: Text('Cash'),
                  ),
                  DropdownMenuItem(
                    value: 'Bank Transfer',
                    child: Text('Bank Transfer'),
                  ),
                  DropdownMenuItem(
                    value: 'Mobile Money',
                    child: Text('Mobile Money'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    depositSource =
                        value ?? 'Cash';
                  });
                },
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                    referenceController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Reference Number',
                  prefixIcon:
                      Icon(Icons.receipt),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                    notesController,
                maxLines: 3,
                decoration:
                    const InputDecoration(
                  labelText: 'Notes',
                  prefixIcon:
                      Icon(Icons.note),
                ),
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed:
              saving
                  ? null
                  : () {
                      Navigator.pop(
                        context,
                      );
                    },
          child: const Text(
            'Cancel',
          ),
        ),

        ElevatedButton.icon(
          icon:
              const Icon(Icons.add_card),
          label:
              const Text('Deposit'),
          onPressed:
              saving
                  ? null
                  : () {
                      final amount =
                          double.tryParse(
                                amountController
                                    .text,
                              ) ??
                              0;

                      if (amount <= 0) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Enter a valid deposit amount',
                            ),
                          ),
                        );
                        return;
                      }

                      Navigator.pop(
                        context,
                        {
                          'amount': amount,
                          'notes':
                              notesController.text,
                          'source':
                              depositSource,
                          'reference':
                              referenceController
                                  .text,
                        },
                      );
                    },
        ),
      ],
    );
  }
}