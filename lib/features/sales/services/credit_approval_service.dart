
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../customers/services/customer_service.dart';


import '../widgets/manager_pin_dialog.dart';


class CreditApprovalService {

  
  //////////////////////////////////////////////////
  // APPROVE CREDIT SALE
  //////////////////////////////////////////////////

  Future<bool> approveCredit({
required BuildContext context,
required String customerPhone,
required String customerName,
required double creditAmount,
required String Function(
double amount,
) moneyFormatter,
}) async {



//////////////////////////////////////////////////
// LOAD CUSTOMER
//////////////////////////////////////////////////

final customer =
await CustomerService
.getCustomerByPhone(
customerPhone,
);

if (customer == null) {
  return false;
}

//////////////////////////////////////////////////
// BLOCKED CUSTOMER CHECK
//////////////////////////////////////////////////

if (customer.isBlocked) {

  if (context.mounted) {

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Customer Blocked',
          ),
          content: Text(
            '${customer.fullName} is blocked and cannot receive credit.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'OK',
              ),
            ),
          ],
        );
      },
    );
  }

  return false;
}

//////////////////////////////////////////////////
// CREDIT DATA
//////////////////////////////////////////////////

final double outstandingBalance =
    customer.outstandingBalance;

final int activeLoans =
    outstandingBalance > 0 ? 1 : 0;

final int overdueLoans =
    customer.overdueDays > 0 ? 1 : 0;

final DateTime? lastCreditDate =
    null;

final double creditLimit =
    customer.creditLimit;

final double exposure =
    outstandingBalance +
    creditAmount;

final double availableCredit =
(
  creditLimit -
  outstandingBalance
).clamp(
  0.0,
  double.infinity,
);

final bool limitExceeded =
    exposure > creditLimit;
//////////////////////////////////////////////////
// PROJECTED RISK
//////////////////////////////////////////////////

String projectedRisk = 'LOW';

if (creditLimit <= 0 ||
limitExceeded ||
overdueLoans > 0) {
projectedRisk = 'HIGH';
} else if (
exposure >= creditLimit * 0.70) {
projectedRisk = 'MEDIUM';
}

//////////////////////////////////////////////////
// CONTEXT SAFETY
//////////////////////////////////////////////////

if (!context.mounted) {
return false;
}

//////////////////////////////////////////////////
// DIALOG
//////////////////////////////////////////////////

final proceed =
await showDialog<bool>(
context: context,
barrierDismissible: false,
builder: (dialogContext) {
return AlertDialog(
title: const Text(
'Credit Approval',
),


    content:
        SingleChildScrollView(
      child: SizedBox(
        width: 450,
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [

            Text(
              customerName,
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            Text(
              customerPhone,
            ),

            const SizedBox(
              height: 16,
            ),

            Text(
              'Credit Limit: '
              '${moneyFormatter(creditLimit)}',
            ),

            Text(
              'Available Credit: '
              '${moneyFormatter(availableCredit)}',
            ),

            Text(
              'Outstanding Debt: '
              '${moneyFormatter(outstandingBalance)}',
            ),

            Text(
              'New Credit: '
              '${moneyFormatter(creditAmount)}',
            ),

            Text(
              'Total Exposure: '
              '${moneyFormatter(exposure)}',
            ),

            const SizedBox(
              height: 16,
            ),

            Text(
              'Active Loans: '
              '$activeLoans',
            ),

            Text(
              'Overdue Loans: '
              '$overdueLoans',
            ),

            if (lastCreditDate !=
                null)
              Text(
                'Last Credit: '
                '${DateFormat('dd MMM yyyy').format(lastCreditDate)}',
              ),

            const SizedBox(
              height: 16,
            ),

            if (limitExceeded)
              Container(
                width:
                    double.infinity,
                padding:
                    const EdgeInsets
                        .all(12),
                decoration:
                    BoxDecoration(
                  color: Colors
                      .red.shade100,
                  borderRadius:
                      BorderRadius
                          .circular(
                    10,
                  ),
                ),
                child: Text(
                  'Credit Limit Exceeded\n'
                  'Limit: ${moneyFormatter(creditLimit)}\n'
                  'Exposure: ${moneyFormatter(exposure)}',
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight
                            .bold,
                  ),
                ),
              ),

            const SizedBox(
              height: 12,
            ),

            Container(
              width:
                  double.infinity,
              padding:
                  const EdgeInsets
                      .all(12),
              decoration:
                  BoxDecoration(
                color:
                    projectedRisk ==
                            'HIGH'
                        ? Colors.red
                            .shade100
                        : projectedRisk ==
                                'MEDIUM'
                            ? Colors
                                .orange
                                .shade100
                            : Colors
                                .green
                                .shade100,
                borderRadius:
                    BorderRadius
                        .circular(
                  10,
                ),
              ),
              child: Text(
                'Projected Risk: '
                '$projectedRisk',
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight
                          .bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),

    actions: [

      TextButton(
        onPressed: () {
          Navigator.of(
            dialogContext,
          ).pop(false);
        },
        child: const Text(
          'Cancel',
        ),
      ),

      ElevatedButton(
        onPressed:
            limitExceeded
                ? null
                : () {
                    Navigator.of(
                      dialogContext,
                    ).pop(true);
                  },
        child: Text(
          limitExceeded
              ? 'Limit Exceeded'
              : 'Continue',
        ),
      ),
    ],
  );
},


);

if (proceed != true) {
return false;
}

if (!context.mounted) {
return false;
}

return await ManagerPinDialog.show(
context,
permission:
'Approve Credit Sale',
);
}
}