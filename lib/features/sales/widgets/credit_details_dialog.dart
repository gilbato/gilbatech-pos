
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/customer_credit_summary_model.dart';
import '../../customers/services/customer_service.dart';
import '../../../shared/utils/currency_helper.dart';

class CreditDetailsResult {
  final String customerId;
  final String customerName;
  final String customerPhone;
  final DateTime dueDate;

  const CreditDetailsResult({
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.dueDate,
  });
}

class CreditDetailsDialog {
  static Future<CreditDetailsResult?> show(
    BuildContext context,
  ) async {

    

    final nameController =
        TextEditingController();

    final phoneController =
        TextEditingController();

    CustomerCreditSummaryModel?
        customerSummary;

    DateTime dueDate =
        DateTime.now().add(
      const Duration(
        days: 30,
      ),
    );

    bool loading = false;

   
    Future<void> lookupCustomer(
      void Function(
        VoidCallback fn,
      )
          setState,
    ) async {

      final phone =
          phoneController.text.trim();

      if (phone.isEmpty) {
        return;
      }

      setState(() {
        loading = true;
      });

      try {

       final customer =
    await CustomerService
        .getCustomerByPhone(
  phone,
);

if (customer == null) {
  customerSummary = null;
  return;
}


customerSummary =
    CustomerCreditSummaryModel(
  customerId: customer.id,

  customerName:
      customer.fullName,

  customerPhone:
      customer.phoneNumber,

  outstandingBalance:
      customer.outstandingBalance,

  creditLimit:
      customer.creditLimit,

  availableCredit:
      (customer.creditLimit -
              customer.outstandingBalance)
          .clamp(
        0.0,
        double.infinity,
      ),

  activeLoans:
      customer.outstandingBalance > 0
          ? 1
          : 0,

  overdueLoans:
      customer.overdueDays > 0
          ? 1
          : 0,

  riskLevel:
      customer.isBlocked
          ? 'BLOCKED'
          : customer.outstandingBalance >
                  customer.creditLimit * 0.7
              ? 'MEDIUM'
              : 'LOW',

  lastCreditDate: null,
);

if (customer.fullName.isNotEmpty &&
    nameController.text.trim().isEmpty) {
  nameController.text =
      customer.fullName;
}

      } catch (_) {

      } finally {

        setState(() {
          loading = false;
        });
      }
    }

    return showDialog<
        CreditDetailsResult>(
      context: context,
      barrierDismissible:
          false,
      builder: (_) {

        return StatefulBuilder(
          builder: (
            context,
            setState,
          ) {

            return AlertDialog(

              title: const Text(
                'Credit Sale',
              ),

              content:
                  SizedBox(
                width: 450,

                child: SingleChildScrollView(

                  child: Column(

                    mainAxisSize:
                        MainAxisSize.min,

                    children: [

                      //////////////////////////////////////////////////
                      // CUSTOMER NAME
                      //////////////////////////////////////////////////

                      TextField(
                        controller:
                            nameController,

                        decoration:
                            const InputDecoration(
                          labelText:
                              'Customer Name',

                          prefixIcon:
                              Icon(
                            Icons.person,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      //////////////////////////////////////////////////
                      // PHONE
                      //////////////////////////////////////////////////

                      TextField(
                        controller:
                            phoneController,

                        keyboardType:
                            TextInputType.phone,

                        onChanged: (_) {

                          lookupCustomer(
                            setState,
                          );
                        },

                        decoration:
                            const InputDecoration(
                          labelText:
                              'Phone Number',

                          prefixIcon:
                              Icon(
                            Icons.phone,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      //////////////////////////////////////////////////
                      // DUE DATE
                      //////////////////////////////////////////////////

                      ListTile(

                        contentPadding:
                            EdgeInsets.zero,

                        leading:
                            const Icon(
                          Icons.calendar_month,
                        ),

                        title: Text(
                          DateFormat(
                            'dd MMM yyyy',
                          ).format(
                            dueDate,
                          ),
                        ),

                        subtitle:
                            const Text(
                          'Due Date',
                        ),

                        onTap:
                            () async {

                          final picked =
                              await showDatePicker(

                            context:
                                context,

                            initialDate:
                                dueDate,

                            firstDate:
                                DateTime.now(),

                            lastDate:
                                DateTime.now()
                                    .add(
                              const Duration(
                                days: 365,
                              ),
                            ),
                          );

                          if (picked !=
                              null) {

                            setState(() {
                              dueDate =
                                  picked;
                            });
                          }
                        },
                      ),

                      //////////////////////////////////////////////////
                      // LOADING
                      //////////////////////////////////////////////////

                      if (loading)

                        const Padding(
                          padding:
                              EdgeInsets.all(
                            16,
                          ),

                          child:
                              CircularProgressIndicator(),
                        ),

                      //////////////////////////////////////////////////
                      // CUSTOMER HISTORY
                      //////////////////////////////////////////////////

                      if (
                          customerSummary !=
                              null)

                        Container(

                          width:
                              double.infinity,

                          margin:
                              const EdgeInsets.only(
                            top: 12,
                          ),

                          padding:
                              const EdgeInsets.all(
                            12,
                          ),

                          decoration:
                              BoxDecoration(

                            color:
                                Colors.grey.shade100,

                            borderRadius:
                                BorderRadius.circular(
                              12,
                            ),

                            border:
                                Border.all(
                              color:
                                  Colors.grey.shade300,
                            ),
                          ),

                          child: Column(

                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              const Text(
                                'Customer Credit History',

                                style:
                                    TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                  fontSize:
                                      16,
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),
FutureBuilder<String>(
  future: CurrencyHelper.money(
    customerSummary!.outstandingBalance,
  ),
  builder: (context, snapshot) {
    return Text(
      'Outstanding Balance: ${snapshot.data ?? ''}',
    );
  },
),

FutureBuilder<String>(
  future: CurrencyHelper.money(
    customerSummary!.creditLimit,
  ),
  builder: (context, snapshot) {
    return Text(
      'Credit Limit: ${snapshot.data ?? ''}',
    );
  },
),

FutureBuilder<String>(
  future: CurrencyHelper.money(
    customerSummary!.availableCredit,
  ),
  builder: (context, snapshot) {
    return Text(
      'Available Credit: ${snapshot.data ?? ''}',
    );
  },
),

const SizedBox(height: 6),

                              Text(
                                'Active Loans: '
                                '${customerSummary!.activeLoans}',
                              ),

                              Text(
                                'Overdue Loans: '
                                '${customerSummary!.overdueLoans}',
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              Container(

                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal:
                                      10,
                                  vertical:
                                      6,
                                ),

                                decoration:
                                    BoxDecoration(

                                  color:
    customerSummary!.riskLevel == 'BLOCKED'
        ? Colors.red.shade200
        : customerSummary!.riskLevel == 'HIGH'
            ? Colors.red.shade100
            : customerSummary!.riskLevel == 'MEDIUM'
                ? Colors.orange.shade100
                : Colors.green.shade100,

                                  borderRadius:
                                      BorderRadius.circular(
                                    8,
                                  ),
                                ),

                                child: Text(
  customerSummary!.riskLevel == 'BLOCKED'
      ? 'CUSTOMER BLOCKED'
      : 'Risk Level: ${customerSummary!.riskLevel}',
  style: const TextStyle(
    fontWeight: FontWeight.bold,
  ),
),
 ),                           ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(
                      context,
                    );
                  },
                  child:
                      const Text(
                    'Cancel',
                  ),
                ),

              ElevatedButton(
  onPressed:
      customerSummary == null ||
              customerSummary!
                      .riskLevel ==
                  'BLOCKED'
          ? null
          : () {

    //////////////////////////////////////////////////
    // VALIDATE NAME
    //////////////////////////////////////////////////

    if (nameController.text
        .trim()
        .isEmpty) {

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Customer name is required',
          ),
        ),
      );

      return;
    }

    //////////////////////////////////////////////////
    // VALIDATE PHONE
    //////////////////////////////////////////////////

    if (phoneController.text
        .trim()
        .isEmpty) {

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Phone number is required',
          ),
        ),
      );

      return;
    }

    //////////////////////////////////////////////////
    // VALIDATE CUSTOMER EXISTS
    //////////////////////////////////////////////////

    if (customerSummary == null) {

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a registered customer',
          ),
        ),
      );

      return;
    }

    //////////////////////////////////////////////////
    // VALIDATE CUSTOMER ID
    //////////////////////////////////////////////////

    if (customerSummary!
        .customerId
        .trim()
        .isEmpty) {

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Customer record not found',
          ),
        ),
      );

      return;
    }

    //////////////////////////////////////////////////
    // DEBUG
    //////////////////////////////////////////////////

    debugPrint(
      'SELECTED CUSTOMER ID = '
      '${customerSummary!.customerId}',
    );

    debugPrint(
      'SELECTED CUSTOMER NAME = '
      '${customerSummary!.customerName}',
    );

    //////////////////////////////////////////////////
    // RETURN RESULT
    //////////////////////////////////////////////////

    Navigator.pop(
      context,

      CreditDetailsResult(

        customerId:
            customerSummary!
                .customerId,

        customerName:
            nameController.text
                .trim(),

        customerPhone:
            phoneController.text
                .trim(),

        dueDate:
            dueDate,
      ),
    );
  },

  child: const Text(
    'Continue',
  
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

