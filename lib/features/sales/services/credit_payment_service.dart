
import '../models/credit_payment_model.dart';
import '../models/sale_model.dart';

import 'credit_payment_box_service.dart';
import 'sales_box_service.dart';

class CreditPaymentService {
//////////////////////////////////////////////////
// OUTSTANDING SALES
//////////////////////////////////////////////////

Future<List<SaleModel>> getOutstandingSales(
  String customerPhone,
) async {
  final box =
      await SalesBoxService.openBox();

  final sales = box.values
      .map(
        (data) => SaleModel.fromMap(
          Map<String, dynamic>.from(data),
        ),
      )
      .where(
        (sale) =>
            sale.customerPhone.trim() ==
                customerPhone.trim() &&
            sale.balance > 0 &&
            !sale.isVoided &&
            !sale.isRefunded,
      )
      .toList();

  sales.sort(
    (a, b) =>
        a.createdAt.compareTo(
      b.createdAt,
    ),
  );

  return sales;
}
  //////////////////////////////////////////////////
  // CUSTOMER BALANCE
  //////////////////////////////////////////////////

  Future<double>
      getCustomerBalance(
    String customerPhone,
  ) async {

    final sales =
        await getOutstandingSales(
      customerPhone,
    );

    return sales.fold<double>(
      0.0,
      (total, sale) =>
          total + sale.balance,
    );
  }

  //////////////////////////////////////////////////
  // SAVE PAYMENT
  //////////////////////////////////////////////////

  Future<void> savePayment({
    required CreditPaymentModel payment,
  }) async {

    final box =
        await CreditPaymentBoxService
            .openBox();

    await box.put(
      payment.id,
      payment.toMap(),
    );
  }

  //////////////////////////////////////////////////
  // CUSTOMER PAYMENTS
  //////////////////////////////////////////////////

  Future<List<CreditPaymentModel>>
      getCustomerPayments(
    String customerPhone,
  ) async {

    final box =
        await CreditPaymentBoxService
            .openBox();

    final payments =
        box.values
            .map(
              (data) =>
                  CreditPaymentModel
                      .fromMap(
                Map<String, dynamic>.from(
                  data,
                ),
              ),
            )
            .where(
              (payment) =>
                  payment.customerPhone
                          .trim() ==
                      customerPhone
                          .trim(),
            )
            .toList();

    payments.sort(
      (a, b) =>
          b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    return payments;
  }

  //////////////////////////////////////////////////
  // TOTAL PAYMENTS
  //////////////////////////////////////////////////

  Future<double>
      getTotalPayments(
    String customerPhone,
  ) async {

    final payments =
        await getCustomerPayments(
      customerPhone,
    );

    return payments.fold<double>(
      0.0,
      (total, payment) =>
          total + payment.amount,
    );
  }

  //////////////////////////////////////////////////
  // APPLY PAYMENT
  //////////////////////////////////////////////////

  Future<double> applyPayment({

    required CreditPaymentModel
        payment,

  }) async {

    final salesBox =
        await SalesBoxService
            .openBox();

    final sales =
        await getOutstandingSales(
      payment.customerPhone,
    );

    double remaining =
        payment.amount;

    //////////////////////////////////////////////////
    // FIFO PAYMENT ALLOCATION
    //////////////////////////////////////////////////

    for (final sale in sales) {

      if (remaining <= 0) {
        break;
      }

      final currentBalance =
          sale.balance;

      if (remaining >=
          currentBalance) {

        remaining -=
            currentBalance;

        final updatedSale =
            sale.copyWith(

          balance: 0,

          creditStatus:
              'PAID',

          amountPaid:
              sale.amountPaid +
                  currentBalance,
        );

        await salesBox.put(
          sale.id,
          updatedSale.toMap(),
        );

      } else {

        final updatedSale =
            sale.copyWith(

          balance:
              currentBalance -
                  remaining,

          amountPaid:
              sale.amountPaid +
                  remaining,
        );

        await salesBox.put(
          sale.id,
          updatedSale.toMap(),
        );

        remaining = 0;
      }
    }

    //////////////////////////////////////////////////
    // SAVE AUDIT RECORD
    //////////////////////////////////////////////////

    await savePayment(
      payment: payment,
    );

    //////////////////////////////////////////////////
    // RETURN OVERPAYMENT
    //////////////////////////////////////////////////

    return remaining;
  }

  //////////////////////////////////////////////////
  // CUSTOMER PAYMENT COUNT
  //////////////////////////////////////////////////

  Future<int>
      getPaymentCount(
    String customerPhone,
  ) async {

    final payments =
        await getCustomerPayments(
      customerPhone,
    );

    return payments.length;
  }

  //////////////////////////////////////////////////
  // LAST PAYMENT
  //////////////////////////////////////////////////

  Future<CreditPaymentModel?>
      getLastPayment(
    String customerPhone,
  ) async {

    final payments =
        await getCustomerPayments(
      customerPhone,
    );

    if (payments.isEmpty) {
      return null;
    }

    return payments.first;
  }
}

