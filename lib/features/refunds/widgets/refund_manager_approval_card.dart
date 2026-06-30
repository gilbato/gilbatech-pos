import 'package:flutter/material.dart';

class RefundManagerApprovalCard
    extends StatelessWidget {

  final bool approved;

  final String approvedBy;

  final VoidCallback onApprove;

  const RefundManagerApprovalCard({
    super.key,
    required this.approved,
    required this.approvedBy,
    required this.onApprove,
  });

  @override
  Widget build(BuildContext context) {

    return Card(

      elevation: 2,

      child: Padding(

        padding:
            const EdgeInsets.all(18),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(
              'Manager Approval',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),

            const SizedBox(height: 15),

            if (approved) ...[

              const Icon(
                Icons.verified,
                color: Colors.green,
                size: 40,
              ),

              const SizedBox(height: 10),

              Text(
                'Approved by $approvedBy',
              ),

            ] else ...[

              ElevatedButton.icon(

                onPressed: onApprove,

                icon: const Icon(
                  Icons.admin_panel_settings,
                ),

                label: const Text(
                  'Request Approval',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}