import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/payment_model.dart';
import '../models/sale_model.dart';


//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/payment_service.dart';
import '../services/checkout_calculation_service.dart';

import '../services/credit_approval_service.dart';
import '../services/customer_blacklist_service.dart';
import '../../customers/services/customer_service.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';
import '../../settings/services/currency_settings_service.dart';

//////////////////////////////////////////////////
// RECEIPTS
//////////////////////////////////////////////////

import '../../receipts/screens/receipt_dialog.dart';
import '../../receipts/services/receipt_builder_service.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import 'manager_pin_dialog.dart';
import 'credit_details_dialog.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

class CheckoutDialog extends StatefulWidget {
  //////////////////////////////////////////////////
  // TOTAL
  //////////////////////////////////////////////////

  final double total;

  //////////////////////////////////////////////////
  // COMPLETE CALLBACK
  //////////////////////////////////////////////////

  final Future<SaleModel> Function({
  required List<PaymentModel> payments,
  required String customerId,
  required String customerName,
  required String customerPhone,
  required bool isCreditSale,
  required DateTime? dueDate,
  required double subtotal,
  required double discountAmount,
  required double taxAmount,
  required double grandTotal,
}) onComplete;

  const CheckoutDialog({
    super.key,
    required this.total,
    required this.onComplete,
  });

  @override
  State<CheckoutDialog> createState() =>
      _CheckoutDialogState();
}

class _CheckoutDialogState
    extends State<CheckoutDialog> {

  //////////////////////////////////////////////////
  // SERVICES
  //////////////////////////////////////////////////

  final PaymentService _paymentService =
      const PaymentService();

  final CheckoutCalculationService
      _calculationService =
      const CheckoutCalculationService();

  final CustomerBlacklistService
    _customerBlacklistService =
    CustomerBlacklistService();   

  final CreditApprovalService
      _creditApprovalService =
      CreditApprovalService();

  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      amountController =
      TextEditingController();

  final TextEditingController
      referenceController =
      TextEditingController();

  final TextEditingController
      customerController =
      TextEditingController();

  final TextEditingController
      phoneController =
      TextEditingController();

  final TextEditingController
      discountController =
      TextEditingController(
    text: '0',
  );

  //////////////////////////////////////////////////
  // PAYMENTS
  //////////////////////////////////////////////////

  final List<PaymentModel> payments =
      [];

  PaymentMethod selectedMethod =
      PaymentMethod.cash;

  //////////////////////////////////////////////////
  // CREDIT
  //////////////////////////////////////////////////
  String selectedCustomerId = '';

  DateTime? dueDate;

  //////////////////////////////////////////////////
  // SETTINGS
  //////////////////////////////////////////////////

  bool enableTax = true;

  double taxPercent = 18.0;

  bool discountEnabled = true;

  bool requireManagerDiscountApproval =
      true;

  double maxDiscountPercentage = 30;

  String currencySymbol = '';

  //////////////////////////////////////////////////
  // TOTALS
  //////////////////////////////////////////////////

  double subtotal = 0;

  double discountPercent = 0;

  double discountAmount = 0;

  double taxAmount = 0;

  double grandTotal = 0;

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = false;

  bool discountApproved = false;

 //////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState() {
  super.initState();

  //////////////////////////////////////////////////
  // INITIAL VALUES
  //////////////////////////////////////////////////

  subtotal = widget.total;

  discountPercent = 0;

  discountAmount = 0;

  taxAmount = 0;

  grandTotal = subtotal;

  //////////////////////////////////////////////////
  // RESET STATE
  //////////////////////////////////////////////////

  loading = false;

  discountApproved = false;

  dueDate = null;

  //////////////////////////////////////////////////
  // CLEAR PAYMENTS
  //////////////////////////////////////////////////

  payments.clear();

  //////////////////////////////////////////////////
  // INITIAL AMOUNT
  //////////////////////////////////////////////////

  amountController.text =
      subtotal.toStringAsFixed(2);

  //////////////////////////////////////////////////
  // LOAD SETTINGS
  //////////////////////////////////////////////////

  WidgetsBinding.instance
      .addPostFrameCallback((_) async {

    await _loadSettings();

    //////////////////////////////////////////////////
    // AFTER TAX/DISCOUNT CALCULATION
    //////////////////////////////////////////////////

    if (!mounted) return;

    amountController.text =
        NumberFormat(
          '#,##0.00',
        ).format(
          grandTotal,
        );

    setState(() {});
  });
}
  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    amountController.dispose();

    referenceController.dispose();

    customerController.dispose();

    phoneController.dispose();

    discountController.dispose();

    super.dispose();
  }

  //////////////////////////////////////////////////
  // LOAD SETTINGS
  //////////////////////////////////////////////////

  Future<void> _loadSettings() async {
    try {
      final receiptSettings =
          await SettingsService
              .getReceiptSettings();

      final currency =
          await CurrencySettingsService
              .getCurrencySettings();

      enableTax =
          receiptSettings['enableTax'] ??
              true;

      taxPercent =
          (receiptSettings[
                      'taxPercentage'] ??
                  18.0)
              .toDouble();

      discountEnabled =
          receiptSettings[
                  'discountEnabled'] ??
              true;

      requireManagerDiscountApproval =
          receiptSettings[
                  'requireManagerDiscountApproval'] ??
              true;

      maxDiscountPercentage =
          (receiptSettings[
                      'maxDiscountPercentage'] ??
                  30.0)
              .toDouble();

      currencySymbol =
          currency[
                  'currencySymbol'] ??
              'TSh';

      _recalculate();
    } catch (e) {
      debugPrint(
        '[CHECKOUT SETTINGS] $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // MONEY FORMAT
  //////////////////////////////////////////////////

  String money(double value) {
    return
        '$currencySymbol ${NumberFormat("#,##0.00").format(value)}';
  }

  //////////////////////////////////////////////////
  // PAID
  //////////////////////////////////////////////////

  double get paid {
    return _paymentService
        .calculatePaid(
      payments,
    );
  }

  //////////////////////////////////////////////////
  // REMAINING
  //////////////////////////////////////////////////

  double get remaining {
    return _paymentService
        .calculateRemaining(
      total: grandTotal,
      paid: paid,
    );
  }

  //////////////////////////////////////////////////
  // CHANGE
  //////////////////////////////////////////////////

  double get change {
    return _paymentService
        .calculateChange(
      total: grandTotal,
      paid: paid,
    );
  }

 //////////////////////////////////////////////////
// RECALCULATE
//////////////////////////////////////////////////

void _recalculate() {

  final result =
      _calculationService.calculate(
    subtotal: subtotal,
    discountPercent: discountPercent,
    enableTax: enableTax,
    taxPercent: taxPercent,
  );

  setState(() {

    //////////////////////////////////////////////////
    // CALCULATED VALUES
    //////////////////////////////////////////////////

    discountAmount =
        result.discountAmount;

    taxAmount =
        result.taxAmount;

    grandTotal =
        result.grandTotal;

    //////////////////////////////////////////////////
// AUTO UPDATE PAYMENT AMOUNT
// ONLY IF NO PAYMENTS HAVE BEEN ADDED
//////////////////////////////////////////////////

if (payments.isEmpty) {

  amountController.text =
      NumberFormat(
        '#,##0.00',
      ).format(
        grandTotal,
      );

} else {

      //////////////////////////////////////////////////
      // UPDATE TO REMAINING BALANCE
      //////////////////////////////////////////////////

      final balance =
          grandTotal - paid;

      amountController.text =
          balance > 0
              ? balance.toStringAsFixed(2)
              : '';

    }
  });
}

  //////////////////////////////////////////////////
  // APPLY DISCOUNT
  //////////////////////////////////////////////////

  Future<void> applyDiscount() async {
    final value =
        double.tryParse(
              discountController.text
                  .trim(),
            ) ??
            0;

    if (value < 0) {
      _showMessage(
        'Invalid discount',
      );
      return;
    }

    if (value >
        maxDiscountPercentage) {
      _showMessage(
        'Maximum discount is '
        '${maxDiscountPercentage.toStringAsFixed(0)}%',
      );
      return;
    }

    if (value > 0 &&
        requireManagerDiscountApproval) {

      final approved =
          await ManagerPinDialog.show(
        context,
        permission:
            'Approve Discount',
      );

      if (!approved) {
        return;
      }

      discountApproved = true;
    }

    discountPercent = value;

    _recalculate();
  }

  //////////////////////////////////////////////////
  // MESSAGE
  //////////////////////////////////////////////////

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content:
            Text(message),
      ),
    );
  }
    //////////////////////////////////////////////////
  // SELECT PAYMENT METHOD
  //////////////////////////////////////////////////

  Future<void> selectMethod(
    PaymentMethod method,
  ) async {

    //////////////////////////////////////////////////
    // CREDIT REQUIRES APPROVAL
    //////////////////////////////////////////////////

    if (method ==
        PaymentMethod.credit) {

      final approved =
          await ManagerPinDialog.show(
        context,
        permission:
            'Credit Approval',
      );

      if (!approved) {
        _showMessage(
          'Credit denied',
        );
        return;
      }
    }

    setState(() {
      selectedMethod = method;
    });
  }

//////////////////////////////////////////////////
// ADD PAYMENT
//////////////////////////////////////////////////

void addPayment() {

  //////////////////////////////////////////////////
  // PARSE AMOUNT
  //////////////////////////////////////////////////

  final amount =
      double.tryParse(
            amountController.text
                .replaceAll(',', '')
                .trim(),
          ) ??
          0;


  //////////////////////////////////////////////////
  // VALIDATION
  //////////////////////////////////////////////////

  if (amount <= 0) {

    _showMessage(
      'Enter a valid amount',
    );

    return;
  }

  if (remaining <= 0) {

    _showMessage(
      'Sale already fully paid',
    );

    return;
  }

  if (amount > remaining) {

    _showMessage(
      'Payment exceeds remaining balance',
    );

    return;
  }

  //////////////////////////////////////////////////
  // CREATE PAYMENT
  //////////////////////////////////////////////////

  final payment =
      _paymentService.createPayment(

    method:
        selectedMethod,

    amount:
        amount,

    reference:
        referenceController.text
            .trim(),

    customerName:
        customerController.text
            .trim(),

    customerPhone:
        phoneController.text
            .trim(),

    dueDate:
        dueDate,

    isCreditPayment:
        selectedMethod ==
            PaymentMethod.credit,
  );

  //////////////////////////////////////////////////
  // UPDATE UI
  //////////////////////////////////////////////////

  setState(() {

    payments.add(
      payment,
    );

    final newRemaining =
        grandTotal - paid;

    amountController.text =
        newRemaining > 0

            ? NumberFormat(
                '#,##0.00',
              ).format(
                newRemaining,
              )

            : '';

    referenceController.clear();
  });

  //////////////////////////////////////////////////
  // SUCCESS
  //////////////////////////////////////////////////

  _showMessage(
    'Payment added successfully',
  );
}

//////////////////////////////////////////////////
// CREDIT DETAILS
//////////////////////////////////////////////////

Future<bool> collectCreditDetails() async {

  final result =
      await CreditDetailsDialog.show(
    context,
  );

  if (result == null) {
    return false;
  }

  selectedCustomerId =
    result.customerId;

customerController.text =
    result.customerName;

phoneController.text =
    result.customerPhone;

dueDate =
    result.dueDate;

  return true;
}
  //////////////////////////////////////////////////
  // HANDLE OUTSTANDING CREDIT
  //////////////////////////////////////////////////

  Future<bool>
      handleOutstandingCredit() async {

    //////////////////////////////////////////////////
    // ASK USER
    //////////////////////////////////////////////////

    final bool? convert =
        await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Outstanding Balance',
          ),

          content: Text(
            'Remaining balance: '
            '${money(remaining)}\n\n'
            'Convert the remaining amount '
            'into a credit sale?',
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child:
                  const Text('No'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child:
                  const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (convert != true) {
      return false;
    }

    //////////////////////////////////////////////////
    // CUSTOMER DETAILS
    //////////////////////////////////////////////////

    final detailsCaptured =
        await collectCreditDetails();

    if (!detailsCaptured) {
      return false;
    }

    //////////////////////////////////////////////////
    // CHECK CUSTOMER DEBT
    //////////////////////////////////////////////////

    final customerPhone =
        phoneController.text.trim();

    final customerName =
        customerController.text.trim();

  //////////////////////////////////////////////////
// CUSTOMER ACCOUNT
//////////////////////////////////////////////////

final customer =
    await CustomerService
        .getCustomerByPhone(
  customerPhone,
);

//////////////////////////////////////////////////
// OUTSTANDING BALANCE
//////////////////////////////////////////////////

final debt =
    customer?.outstandingBalance ?? 0;

//////////////////////////////////////////////////
// ACTIVE LOANS
//////////////////////////////////////////////////

final activeLoans =
    debt > 0 ? 1 : 0;

//////////////////////////////////////////////////
// OVERDUE LOANS
//////////////////////////////////////////////////

final overdueLoans =
    (customer?.overdueDays ?? 0) > 0
        ? 1
        : 0;
//////////////////////////////////////////////////
// CONTEXT SAFETY
//////////////////////////////////////////////////

if (!mounted) {
  return false;
}

//////////////////////////////////////////////////
// CUSTOMER HAS DEBT
//////////////////////////////////////////////////

if (debt > 0) {
  final proceed =
      await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text(
          'Customer Credit History',
        ),

        content: Column(
          mainAxisSize:
              MainAxisSize.min,

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Text(
              'Customer: $customerName',
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              'Outstanding: ${money(debt)}',
            ),

            Text(
              'Active Loans: $activeLoans',
            ),

            Text(
              'Overdue Loans: $overdueLoans',
            ),
          ],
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
            onPressed: () {
              Navigator.of(
                dialogContext,
              ).pop(true);
            },
            child: const Text(
              'Continue',
            ),
          ),
        ],
      );
    },
  );

  //////////////////////////////////////////////////
// STATE SAFETY
//////////////////////////////////////////////////

if (!mounted) {
  return false;
}

if (proceed != true) {
  return false;
}
}
    //////////////////////////////////////////////////
    // MANAGER APPROVAL
    //////////////////////////////////////////////////

    final approved =
    await _creditApprovalService
        .approveCredit(
  context: context,
  customerPhone: customerPhone,
  customerName: customerName,
  creditAmount: remaining,
  moneyFormatter: money,
);

final blacklisted =
    await _customerBlacklistService
        .isBlacklisted(
  customerPhone,
);

if (!mounted) {
  return false;
}

if (blacklisted) {

  final reason =
      await _customerBlacklistService
          .getBlacklistReason(
    customerPhone,
  );

  _showMessage(
    'Customer is blacklisted.\n$reason',
  );

  return false;
}

if (!mounted) {
  return false;
}

if (!approved) {
  _showMessage(
    'Credit sale denied',
  );

  return false;
}

    //////////////////////////////////////////////////
    // CREATE CREDIT PAYMENT
    //////////////////////////////////////////////////

    final creditAmount =
        remaining;

    if (creditAmount <= 0) {

      _showMessage(
        'No remaining balance found',
      );

      return false;
    }

    payments.add(
      _paymentService.createPayment(
        method:
            PaymentMethod.credit,

        amount:
            creditAmount,

        customerName:
            customerName,

        customerPhone:
            customerPhone,

        dueDate:
            dueDate,

        approvedBy:
            'Manager',

        isCreditPayment:
            true,
      ),
    );

    if (mounted) {
      setState(() {});
    }

    return true;
  }
    //////////////////////////////////////////////////
  // COMPLETE SALE
  //////////////////////////////////////////////////

  Future<void> complete() async {

    try {

      //////////////////////////////////////////////////
      // VALIDATE
      //////////////////////////////////////////////////

      if (payments.isEmpty) {

        _showMessage(
          'No payment added',
        );

        return;
      }

      //////////////////////////////////////////////////
      // CREDIT CHECK
      //////////////////////////////////////////////////

      bool hasCredit =
          payments.any(
        (payment) =>
            payment.method ==
            PaymentMethod.credit,
      );

      //////////////////////////////////////////////////
      // CONVERT BALANCE
      //////////////////////////////////////////////////

      if (
          remaining > 0 &&
          !hasCredit
      ) {

        final converted =
            await handleOutstandingCredit();

        if (!converted) {
          return;
        }

        hasCredit = true;
      }

      //////////////////////////////////////////////////
      // LOADING
      //////////////////////////////////////////////////

      setState(() {
        loading = true;
      });

      //////////////////////////////////////////////////
      // SAVE SALE
      //////////////////////////////////////////////////

      final SaleModel sale =
    await widget.onComplete(

  payments: payments,

  customerId:
      selectedCustomerId,

  customerName:
      customerController.text.trim(),

  customerPhone:
      phoneController.text.trim(),

  isCreditSale: hasCredit,

  dueDate: dueDate,

  subtotal: subtotal,

  discountAmount: discountAmount,

  taxAmount: taxAmount,

  grandTotal: grandTotal,
);
      //////////////////////////////////////////////////
      // SAFETY
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

//////////////////////////////////////////////////
// RECEIPT
//////////////////////////////////////////////////

final receipt =
    ReceiptBuilderService.build(
  sale,
);

if (!mounted) {
  return;
}

Navigator.of(context).pop();

await Future.delayed(
  const Duration(
    milliseconds: 300,
  ),
);

if (!mounted) {
  return;
}

await showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) {
    return ReceiptDialog(
      receipt: receipt,
    );
  },
);
    } catch (e) {

      _showMessage(
        e.toString(),
      );

    } finally {

      if (mounted) {

        setState(() {
          loading = false;
        });

      }
    }
  }
 //////////////////////////////////////////////////
// SUMMARY ROW
//////////////////////////////////////////////////

Widget summary(
  String title,
  String value,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(
      vertical: 6,
    ),
    child: Row(
      crossAxisAlignment:
          CrossAxisAlignment.center,
      children: [

        //////////////////////////////////////////////////
        // TITLE
        //////////////////////////////////////////////////

        Expanded(
          flex: 5,
          child: Text(
            title,
            maxLines: 2,
            softWrap: true,
            style: const TextStyle(
              fontSize: 15,
              fontWeight:
                  FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        //////////////////////////////////////////////////
        // VALUE
        //////////////////////////////////////////////////

        Expanded(
          flex: 5,
          child: Align(
            alignment:
                Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment:
                  Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                textAlign:
                    TextAlign.right,
                style:
                    const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {

    return Dialog(

      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
          20,
        ),
      ),

      child: Container(

        width: 600,

        padding:
            const EdgeInsets.all(
          20,
        ),

        child:
            SingleChildScrollView(

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment
                    .stretch,

            children: [

              //////////////////////////////////////////////////
              // TITLE
              //////////////////////////////////////////////////

              const Text(
                'Checkout',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              //////////////////////////////////////////////////
              // TOTAL
              //////////////////////////////////////////////////

              Text(
                money(
                  grandTotal,
                ),
                textAlign:
                    TextAlign.center,
                style:
                    const TextStyle(
                  fontSize: 32,
                  fontWeight:
                      FontWeight.bold,
                  color:
                      AppColors.primary,
                ),
              ),

              const SizedBox(
                height: 20,
              ),

  //////////////////////////////////////////////////
// PAYMENT METHODS
//////////////////////////////////////////////////

Wrap(
  spacing: 10,
  runSpacing: 10,
  children: PaymentMethod.values.map(
    (method) {
      String label;

      switch (method) {
        case PaymentMethod.cash:
          label = 'Cash';
          break;

        case PaymentMethod.mobileMoney:
          label = 'Mobile Money';
          break;

        case PaymentMethod.bank:
          label = 'Bank';
          break;

        case PaymentMethod.card:
          label = 'Card';
          break;

        case PaymentMethod.credit:
          label = 'Credit';
          break;

         case PaymentMethod.smartBudget:
         label = 'Smart Budget';
         break;

      }

      return ChoiceChip(
        selected:
            selectedMethod == method,

        label: Text(label),

        onSelected: (_) {
          selectMethod(method);
        },
      );
    },
  ).toList(),
),

const SizedBox(
  height: 20,
),
              //////////////////////////////////////////////////
              // DISCOUNT
              //////////////////////////////////////////////////

              if (discountEnabled)
                Column(
                  children: [

                    TextField(
                      controller:
                          discountController,

                      keyboardType:
                          TextInputType
                              .number,

                      decoration:
                          const InputDecoration(
                        labelText:
                            'Discount %',
                        prefixIcon:
                            Icon(
                          Icons.discount,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    SizedBox(
                      width:
                          double.infinity,

                      child:
                          ElevatedButton(
                        onPressed:
                            applyDiscount,

                        child:
                            const Text(
                          'Apply Discount',
                        ),
                      ),
                    ),
                  ],
                ),

              const SizedBox(
                height: 20,
              ),

              //////////////////////////////////////////////////
              // AMOUNT
              //////////////////////////////////////////////////

              if (remaining > 0)
                TextField(
                  controller:
                      amountController,

                  keyboardType:
                      TextInputType
                          .number,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Amount',
                    prefixIcon:
                        Icon(
                      Icons.money,
                    ),
                  ),
                ),

              const SizedBox(
                height: 12,
              ),

              //////////////////////////////////////////////////
              // REFERENCE
              //////////////////////////////////////////////////

              if (
                  selectedMethod ==
                      PaymentMethod
                          .mobileMoney ||
                  selectedMethod ==
                      PaymentMethod
                          .bank ||
                  selectedMethod ==
                      PaymentMethod
                          .card)

                TextField(
                  controller:
                      referenceController,

                  decoration:
                      const InputDecoration(
                    labelText:
                        'Reference Number',
                    prefixIcon:
                        Icon(
                      Icons.receipt,
                    ),
                  ),
                ),

              const SizedBox(
                height: 12,
              ),

              //////////////////////////////////////////////////
              // ADD PAYMENT
              //////////////////////////////////////////////////

              SizedBox(
                width:
                    double.infinity,

                child:
                    ElevatedButton(
                  onPressed:
                      remaining <= 0
                          ? null
                          : addPayment,

                  child: Text(
                    remaining <= 0
                        ? 'FULLY PAID'
                        : 'ADD PAYMENT',
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              //////////////////////////////////////////////////
              // PAYMENTS
              //////////////////////////////////////////////////

              if (payments.isNotEmpty)

                Container(

                  padding:
                      const EdgeInsets
                          .all(12),

                  decoration:
                      BoxDecoration(
                    color: Colors
                        .grey
                        .shade100,

                    borderRadius:
                        BorderRadius
                            .circular(
                      12,
                    ),
                  ),

                  child: Column(

                    children:
                        payments.map(
                      (payment) {

                        return ListTile(

                          dense: true,

                          title: Text(
                            payment
                                .displayName,
                          ),

                          trailing:
                              Text(
                            money(
                              payment
                                  .amount,
                            ),
                          ),
                        );
                      },
                    ).toList(),
                  ),
                ),

              const SizedBox(
                height: 20,
              ),

              //////////////////////////////////////////////////
// SUMMARY
//////////////////////////////////////////////////

Container(
  padding: const EdgeInsets.all(
    16,
  ),
  decoration: BoxDecoration(
    color: Colors.grey.shade100,
    borderRadius:
        BorderRadius.circular(
      12,
    ),
    border: Border.all(
      color: Colors.grey.shade300,
    ),
  ),
  child: Column(
    children: [

      //////////////////////////////////////////////////
      // SALES DETAILS
      //////////////////////////////////////////////////

      summary(
        'SUBTOTAL',
        money(
          subtotal,
        ),
      ),

      summary(
        'DISCOUNT',
        discountAmount > 0
            ? '- ${money(discountAmount)}'
            : money(0),
      ),

      summary(
        'NET ',
        money(
          subtotal -
              discountAmount,
        ),
      ),

      if (enableTax)
        summary(
          'VAT (${taxPercent.toStringAsFixed(0)}%)',
          money(
            taxAmount,
          ),
        ),

      const Padding(
        padding: EdgeInsets.symmetric(
          vertical: 8,
        ),
        child: Divider(
          thickness: 1,
        ),
      ),

      //////////////////////////////////////////////////
      // PAYMENT DETAILS
      //////////////////////////////////////////////////

      summary(
        'TOTAL',
        money(
          grandTotal,
        ),
      ),

      summary(
        'PAID',
        money(
          paid,
        ),
      ),

      summary(
        'BALANCE',
        money(
          remaining,
        ),
      ),

      summary(
        'CHANGE',
        money(
          change,
        ),
      ),
    ],
  ),
),

const SizedBox(
  height: 20,
),
              //////////////////////////////////////////////////
              // COMPLETE
              //////////////////////////////////////////////////

              SizedBox(

                width:
                    double.infinity,

                height: 55,

                child:
                    ElevatedButton(

                  onPressed:
                      loading
                          ? null
                          : complete,

                  child: loading

                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child:
                              CircularProgressIndicator(
                            strokeWidth:
                                2,
                          ),
                        )

                      : const Text(
                          'COMPLETE SALE',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}