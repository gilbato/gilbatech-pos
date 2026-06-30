import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../../sales/services/credit_payment_allocation_service.dart';

import '../models/customer_payment_model.dart';
import 'customer_service.dart';
import 'customer_activity_logger.dart';

class CustomerPaymentService {
  CustomerPaymentService._();

  static const String _paymentsKey =
      'gilbatech_customer_payments';

  //////////////////////////////////////////////////
// RECORD PAYMENT
//////////////////////////////////////////////////

static Future<void> recordPayment(
  CustomerPaymentModel payment,
) async {

  final payments =
      await getAllPayments();

  final exists = payments.any(
    (e) => e.id == payment.id,
  );

  if (exists) {
    return;
  }

  //////////////////////////////////////////////////
  // SAVE PAYMENT RECORD
  //////////////////////////////////////////////////

  payments.add(payment);

  await _savePayments(
    payments,
  );

  //////////////////////////////////////////////////
  // LOAD CUSTOMER
  //////////////////////////////////////////////////

  final customer =
      await CustomerService.getCustomerById(
    payment.customerId,
  );

  if (customer == null) {
    return;
  }

  //////////////////////////////////////////////////
  // UPDATE CUSTOMER TOTALS
  //////////////////////////////////////////////////

  final updatedCustomer =
      customer.copyWith(
    totalPaid:
        customer.totalPaid +
            payment.amount,

    outstandingBalance:
        (customer.outstandingBalance -
                payment.amount)
            .clamp(
      0.0,
      double.infinity,
    ),
  );

  await CustomerService.updateCustomer(
    updatedCustomer,
  );

  await CustomerActivityLogger
    .payment(
  customerId:
      payment.customerId,
  amount:
      payment.amount,
);

  //////////////////////////////////////////////////
  // ALLOCATE PAYMENT TO
  // CREDIT SALES / INVOICES
  //////////////////////////////////////////////////

  await CreditPaymentAllocationService
      .applyPayment(
    customerPhone:
        customer.phoneNumber,
    amount: payment.amount,
  );
}

  //////////////////////////////////////////////////
  // GET ALL PAYMENTS
  //////////////////////////////////////////////////

  static Future<List<CustomerPaymentModel>>
      getAllPayments() async {
    final prefs =
        await SharedPreferences.getInstance();

    final data =
        prefs.getStringList(
              _paymentsKey,
            ) ??
            [];

    final payments =
        data.map((e) {
      return CustomerPaymentModel.fromJson(
        jsonDecode(e),
      );
    }).toList();

    payments.sort(
      (a, b) => b.paymentDate.compareTo(
        a.paymentDate,
      ),
    );

    return payments;
  }

  //////////////////////////////////////////////////
  // GET PAYMENT
  //////////////////////////////////////////////////

  static Future<CustomerPaymentModel?>
      getPaymentById(
    String paymentId,
  ) async {
    final payments =
        await getAllPayments();

    try {
      return payments.firstWhere(
        (e) => e.id == paymentId,
      );
    } catch (_) {
      return null;
    }
  }

  //////////////////////////////////////////////////
  // CUSTOMER PAYMENTS
  //////////////////////////////////////////////////

  static Future<List<CustomerPaymentModel>>
      getPaymentsByCustomer(
    String customerId,
  ) async {
    final payments =
        await getAllPayments();

    return payments
        .where(
          (e) =>
              e.customerId ==
              customerId,
        )
        .toList();
  }

  //////////////////////////////////////////////////
  // RECENT PAYMENTS
  //////////////////////////////////////////////////

  static Future<List<CustomerPaymentModel>>
      getRecentPayments({
    int limit = 20,
  }) async {
    final payments =
        await getAllPayments();

    return payments
        .take(limit)
        .toList();
  }

  //////////////////////////////////////////////////
// TOTAL COLLECTED
//////////////////////////////////////////////////

static Future<double>
    getTotalCollected() async {
  final payments =
      await getAllPayments();

  double total = 0.0;

  for (final payment
      in payments) {
    total += payment.amount;
  }

  return total;
}

  //////////////////////////////////////////////////
  // CUSTOMER TOTAL COLLECTED
  //////////////////////////////////////////////////

  static Future<double>
    getCustomerTotalCollected(
  String customerId,
) async {
  final payments =
      await getPaymentsByCustomer(
    customerId,
  );

  double total = 0.0;

  for (final payment
      in payments) {
    total += payment.amount;
  }

  return total;
}
  //////////////////////////////////////////////////
  // TODAY COLLECTIONS
  //////////////////////////////////////////////////

  static Future<double>
      getCollectedToday() async {
    final payments =
        await getAllPayments();

    final now = DateTime.now();

    double total = 0.0;

    for (final payment
        in payments) {
      if (payment.paymentDate.year ==
              now.year &&
          payment.paymentDate.month ==
              now.month &&
          payment.paymentDate.day ==
              now.day) {
        total += payment.amount;
      }
    }

    return total;
  }

  //////////////////////////////////////////////////
  // MONTH COLLECTIONS
  //////////////////////////////////////////////////

  static Future<double>
      getCollectedThisMonth() async {
    final payments =
        await getAllPayments();

    final now = DateTime.now();

    double total = 0.0;

    for (final payment
        in payments) {
      if (payment.paymentDate.year ==
              now.year &&
          payment.paymentDate.month ==
              now.month) {
        total += payment.amount;
      }
    }

    return total;
  }

  //////////////////////////////////////////////////
  // DELETE PAYMENT
  //////////////////////////////////////////////////

  static Future<void>
      deletePayment(
    String paymentId,
  ) async {
    final payments =
        await getAllPayments();

    final paymentIndex =
        payments.indexWhere(
      (e) => e.id == paymentId,
    );

    if (paymentIndex == -1) {
      return;
    }

    final payment =
        payments[paymentIndex];

    final customer =
        await CustomerService.getCustomerById(
      payment.customerId,
    );

    if (customer != null) {
      await CustomerService.updateCustomer(
        customer.copyWith(
          totalPaid:
              customer.totalPaid -
                  payment.amount,
          outstandingBalance:
              customer.outstandingBalance +
                  payment.amount,
        ),
      );
    }

    payments.removeAt(
      paymentIndex,
    );

    await _savePayments(
      payments,
    );
  }

  //////////////////////////////////////////////////
  // CLEAR ALL PAYMENTS
  //////////////////////////////////////////////////

  static Future<void>
      clearPayments() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(
      _paymentsKey,
    );
  }

  //////////////////////////////////////////////////
  // SAVE
  //////////////////////////////////////////////////

  static Future<void> _savePayments(
    List<CustomerPaymentModel>
        payments,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setStringList(
      _paymentsKey,
      payments
          .map(
            (e) => jsonEncode(
              e.toJson(),
            ),
          )
          .toList(),
    );
  }
}