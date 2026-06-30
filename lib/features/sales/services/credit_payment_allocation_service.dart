
import 'sales_box_service.dart';
import 'credit_customer_service.dart';

class CreditPaymentAllocationService {
  CreditPaymentAllocationService._();

  static Future<void> applyPayment({
    required String customerPhone,
    required double amount,
  }) async {

    final service =
        CreditCustomerService();

    final sales =
        await service
            .getOutstandingCredits(
      customerPhone,
    );

    sales.sort(
      (a, b) =>
          a.createdAt.compareTo(
        b.createdAt,
      ),
    );

    double remaining =
        amount;

    for (final sale in sales) {

      if (remaining <= 0) {
        break;
      }

      final allocation =
          remaining >
                  sale.balance
              ? sale.balance
              : remaining;

      final newBalance =
          sale.balance -
              allocation;

      final updatedSale =
          sale.copyWith(
        amountPaid:
            sale.amountPaid +
                allocation,

        balance:
            newBalance,

        creditStatus:
            newBalance <= 0
                ? 'paid'
                : 'partial',

        updatedAt:
            DateTime.now(),
      );

      await SalesBoxService
          .updateSale(
        updatedSale,
      );

      remaining -=
          allocation;
    }
  }
}