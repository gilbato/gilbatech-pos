
import '../models/customer_statement_entry_model.dart';
import 'customer_payment_service.dart';
import 'customer_service.dart';

class CustomerStatementService {
  CustomerStatementService._();

  //////////////////////////////////////////////////
  // CUSTOMER STATEMENT
  //////////////////////////////////////////////////

  static Future<List<CustomerStatementEntryModel>>
      getCustomerStatement(
    String customerId,
  ) async {
    final customer =
        await CustomerService.getCustomerById(
      customerId,
    );

    if (customer == null) {
      return [];
    }

    final List<CustomerStatementEntryModel>
        entries = [];

    //////////////////////////////////////////////////
    // OPENING BALANCE
    //////////////////////////////////////////////////

    final payments =
    await CustomerPaymentService
        .getPaymentsByCustomer(
  customerId,
);

double totalPaid = 0;

for (final payment in payments) {
  totalPaid += payment.amount;
}

final openingBalance =
    customer.outstandingBalance +
    totalPaid;

entries.add(
  CustomerStatementEntryModel(
    id: 'OPENING-$customerId',
    customerId: customerId,
    type: 'OPENING',
    reference: 'OPENING',
    description: 'Total Credit Issued',
    notes: '',
    debit: openingBalance,
    credit: 0,
    balance: openingBalance,
    createdAt: customer.createdAt,
  ),
);
   //////////////////////////////////////////////////
// PAYMENTS
//////////////////////////////////////////////////

double runningBalance =
    openingBalance;

payments.sort(
  (a, b) => a.paymentDate.compareTo(
    b.paymentDate,
  ),
);

for (final payment in payments) {

  runningBalance =
      (runningBalance - payment.amount)
          .clamp(
            0.0,
            double.infinity,
          );

  entries.add(
  CustomerStatementEntryModel(
    id: payment.id,
    customerId: customerId,
    type: 'PAYMENT',
    reference:
        payment.reference.isEmpty
            ? payment.id
            : payment.reference,
    description:
        'Payment (${payment.paymentMethod})',
    notes: payment.notes,
    debit: 0,
    credit: payment.amount,
    balance: runningBalance,
    createdAt:
        payment.paymentDate,
  ),
);
}
    //////////////////////////////////////////////////
    // SORT
    //////////////////////////////////////////////////

    entries.sort(
      (a, b) => a.createdAt.compareTo(
        b.createdAt,
      ),
    );

    return entries;
  }

  //////////////////////////////////////////////////
  // CURRENT BALANCE
  //////////////////////////////////////////////////

  static Future<double>
      getCurrentBalance(
    String customerId,
  ) async {
    final customer =
        await CustomerService.getCustomerById(
      customerId,
    );

    return customer?.outstandingBalance ??
        0;
  }

  //////////////////////////////////////////////////
  // TOTAL CREDIT
  //////////////////////////////////////////////////

  static Future<double>
      getTotalCredit(
    String customerId,
  ) async {
    final customer =
        await CustomerService.getCustomerById(
      customerId,
    );

    return customer?.totalCredit ?? 0;
  }

  //////////////////////////////////////////////////
  // TOTAL PAID
  //////////////////////////////////////////////////

  static Future<double>
      getTotalPaid(
    String customerId,
  ) async {
    final customer =
        await CustomerService.getCustomerById(
      customerId,
    );

    return customer?.totalPaid ?? 0;
  }

  //////////////////////////////////////////////////
  // ACCOUNT SUMMARY
  //////////////////////////////////////////////////

  static Future<Map<String, dynamic>>
      getAccountSummary(
    String customerId,
  ) async {
    final customer =
        await CustomerService.getCustomerById(
      customerId,
    );

    if (customer == null) {
      return {};
    }

    return {
      'customerName':
          customer.fullName,
      'customerCode':
          customer.customerCode,
      'creditLimit':
          customer.creditLimit,
      'totalCredit':
          customer.totalCredit,
      'totalPaid':
          customer.totalPaid,
      'outstandingBalance':
          customer.outstandingBalance,
      'riskScore':
          customer.riskScore,
      'overdueDays':
          customer.overdueDays,
      'isBlocked':
          customer.isBlocked,
    };
  }
}