
import '../models/sale_model.dart';

import 'sales_box_service.dart';

class DebtorModel {

  final String customerName;

  final String customerPhone;

  final double outstandingBalance;

  final int activeLoans;

  final int overdueLoans;

  const DebtorModel({

    required this.customerName,

    required this.customerPhone,

    required this.outstandingBalance,

    required this.activeLoans,

    required this.overdueLoans,
  });
}

class TopDebtorsService {

  //////////////////////////////////////////////////
  // TOP DEBTORS
  //////////////////////////////////////////////////

  Future<List<DebtorModel>>
      getTopDebtors({

    int limit = 10,

  }) async {

    final box =
        await SalesBoxService.openBox();

    final sales =
        box.values
            .map(
              (data) => SaleModel.fromMap(
                Map<String, dynamic>.from(
                  data,
                ),
              ),
            )
            .where(
              (sale) =>
                  !sale.isVoided &&
                  sale.balance > 0,
            )
            .toList();

    final Map<String,
        List<SaleModel>>
        grouped = {};

    for (final sale in sales) {

      grouped.putIfAbsent(
        sale.customerPhone,
        () => [],
      );

      grouped[
          sale.customerPhone]!
          .add(sale);
    }

    final debtors =
        grouped.entries.map(
      (entry) {

        final customerSales =
            entry.value;

        final firstSale =
            customerSales.first;

        double balance = 0;

        int activeLoans = 0;

        int overdueLoans = 0;

        for (final sale
            in customerSales) {

          balance +=
              sale.balance;

          if (sale.balance > 0) {
            activeLoans++;
          }

          if (sale.isOverdue) {
            overdueLoans++;
          }
        }

        return DebtorModel(

          customerName:
              firstSale.customerName,

          customerPhone:
              firstSale.customerPhone,

          outstandingBalance:
              balance,

          activeLoans:
              activeLoans,

          overdueLoans:
              overdueLoans,
        );
      },
    ).toList();

    debtors.sort(
      (a, b) =>
          b.outstandingBalance
              .compareTo(
        a.outstandingBalance,
      ),
    );

    return debtors
        .take(limit)
        .toList();
  }
}

