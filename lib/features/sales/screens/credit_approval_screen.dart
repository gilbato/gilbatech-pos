import 'package:flutter/material.dart';

import '../../customers/models/customer_model.dart';

class CreditApprovalScreen extends StatefulWidget {
  final CustomerModel customer;
  final double requestedAmount;

  const CreditApprovalScreen({
    super.key,
    required this.customer,
    required this.requestedAmount,
  });

  @override
  State<CreditApprovalScreen> createState() =>
      _CreditApprovalScreenState();
}

class _CreditApprovalScreenState
    extends State<CreditApprovalScreen> {
  final notesController =
      TextEditingController();

  bool isProcessing = false;

  bool get exceedsLimit {
    return widget.customer
            .outstandingBalance +
        widget.requestedAmount >
        widget.customer.creditLimit;
  }

  bool get isBlocked {
    return widget.customer.isBlocked;
  }

  bool get isHighRisk {
    return widget.customer.isHighRisk;
  }

  Color get riskColor {
    if (isBlocked) {
      return Colors.red;
    }

    if (isHighRisk) {
      return Colors.orange;
    }

    return Colors.green;
  }

  String get riskStatus {
    if (isBlocked) {
      return 'BLOCKED';
    }

    if (isHighRisk) {
      return 'HIGH RISK';
    }

    return 'APPROVED RISK LEVEL';
  }

  Future<void> approveCredit() async {
    setState(() {
      isProcessing = true;
    });

    await Future.delayed(
      const Duration(
        milliseconds: 800,
      ),
    );

    if (!mounted) return;

    Navigator.pop(
      context,
      true,
    );
  }

  Future<void> rejectCredit() async {
    setState(() {
      isProcessing = true;
    });

    await Future.delayed(
      const Duration(
        milliseconds: 500,
      ),
    );

    if (!mounted) return;

    Navigator.pop(
      context,
      false,
    );
  }

  Widget buildInfoTile({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final projectedBalance =
        widget.customer
                .outstandingBalance +
            widget.requestedAmount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Credit Approval',
        ),
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            //////////////////////////////////////////////////
            // CUSTOMER
            //////////////////////////////////////////////////

            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      child: Text(
                        widget.customer
                            .fullName[0]
                            .toUpperCase(),
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    Text(
                      widget
                          .customer.fullName,
                      style:
                          const TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    Text(
                      widget.customer
                          .customerCode,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // CREDIT DETAILS
            //////////////////////////////////////////////////

            const Text(
              'Credit Assessment',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            buildInfoTile(
              title:
                  'Requested Amount',
              value: widget
                  .requestedAmount
                  .toStringAsFixed(
                2,
              ),
              icon:
                  Icons.point_of_sale,
            ),

            buildInfoTile(
              title: 'Credit Limit',
              value: widget
                  .customer.creditLimit
                  .toStringAsFixed(
                2,
              ),
              icon:
                  Icons.credit_score,
            ),

            buildInfoTile(
              title:
                  'Outstanding Debt',
              value: widget
                  .customer
                  .outstandingBalance
                  .toStringAsFixed(
                2,
              ),
              icon:
                  Icons.warning,
            ),

            buildInfoTile(
              title:
                  'Projected Balance',
              value:
                  projectedBalance
                      .toStringAsFixed(
                2,
              ),
              icon:
                  Icons.analytics,
            ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // RISK STATUS
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(
                16,
              ),

              decoration:
                  BoxDecoration(
                color: riskColor
                    .withValues(
                  alpha: 0.10,
                ),

                borderRadius:
                    BorderRadius
                        .circular(
                  16,
                ),

                border: Border.all(
                  color: riskColor
                      .withValues(
                    alpha: 0.25,
                  ),
                ),
              ),

              child: Column(
                children: [
                  Icon(
                    Icons.shield,
                    color: riskColor,
                    size: 40,
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    riskStatus,
                    style: TextStyle(
                      color:
                          riskColor,
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // WARNINGS
            //////////////////////////////////////////////////

            if (exceedsLimit)
              Card(
                color: Colors.red
                    .withValues(
                  alpha: 0.10,
                ),

                child: const ListTile(
                  leading: Icon(
                    Icons.error,
                    color: Colors.red,
                  ),
                  title: Text(
                    'Credit limit exceeded.',
                  ),
                ),
              ),

            if (isBlocked)
              Card(
                color: Colors.red
                    .withValues(
                  alpha: 0.10,
                ),

                child: const ListTile(
                  leading: Icon(
                    Icons.block,
                    color: Colors.red,
                  ),
                  title: Text(
                    'Customer is blacklisted.',
                  ),
                ),
              ),

            if (isHighRisk)
              Card(
                color: Colors.orange
                    .withValues(
                  alpha: 0.10,
                ),

                child: const ListTile(
                  leading: Icon(
                    Icons.warning,
                    color:
                        Colors.orange,
                  ),
                  title: Text(
                    'Customer is classified as high risk.',
                  ),
                ),
              ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // APPROVAL NOTES
            //////////////////////////////////////////////////

            TextField(
              controller:
                  notesController,
              maxLines: 4,

              decoration:
                  const InputDecoration(
                labelText:
                    'Approval Notes',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // ACTIONS
            //////////////////////////////////////////////////

            Row(
              children: [
                Expanded(
                  child:
                      ElevatedButton.icon(
                    onPressed:
                        isProcessing
                            ? null
                            : rejectCredit,

                    icon: const Icon(
                      Icons.close,
                    ),

                    label: const Text(
                      'Reject',
                    ),
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child:
                      ElevatedButton.icon(
                    onPressed:
                        isProcessing ||
                                isBlocked
                            ? null
                            : approveCredit,

                    icon: const Icon(
                      Icons.check,
                    ),

                    label: Text(
                      exceedsLimit
                          ? 'Override'
                          : 'Approve',
                    ),
                  ),
                ),
              ],
            ),

            if (isProcessing)
              const Padding(
                padding:
                    EdgeInsets.only(
                  top: 20,
                ),
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}