
import '../models/sale_model.dart';


import 'sales_box_service.dart';
import '../models/credit_payment_model.dart';

import 'credit_payment_box_service.dart';

class CreditAnalyticsService {

  //////////////////////////////////////////////////
  // DEPENDENCIES
  //////////////////////////////////////////////////

  

  //////////////////////////////////////////////////
  // ALL SALES
  //////////////////////////////////////////////////

  Future<List<SaleModel>>
      _getAllSales()
  async {

    final box =
        await SalesBoxService.openBox();

    return box.values
        .map(
          (data) => SaleModel.fromMap(
            Map<String, dynamic>.from(
              data,
            ),
          ),
        )
        .where(
          (sale) => !sale.isVoided,
        )
        .toList();
  }

  //////////////////////////////////////////////////
  // TOTAL OUTSTANDING
  //////////////////////////////////////////////////

  Future<double>
      getTotalOutstanding()
  async {

    final sales =
        await _getAllSales();

    return sales.fold<double>(
      0.0,
      (total, sale) =>
          total + sale.balance,
    );
  }

  //////////////////////////////////////////////////
// HIGH RISK CUSTOMERS
//////////////////////////////////////////////////

Future<int> getHighRiskCustomers()
async {

  final box =
      await SalesBoxService.openBox();

  final customers =
      <String>{};

  for (final data in box.values) {

    final sale =
        SaleModel.fromMap(
      Map<String, dynamic>.from(
        data,
      ),
    );

    if (sale.balance <= 0) {
      continue;
    }

    if (sale.isOverdue) {
      customers.add(
        sale.customerPhone,
      );
    }
  }

  return customers.length;
}

  //////////////////////////////////////////////////
  // TOTAL OVERDUE
  //////////////////////////////////////////////////

  Future<double>
      getTotalOverdue()
  async {

    final sales =
        await _getAllSales();

    return sales
        .where(
          (sale) =>
              sale.balance > 0 &&
              sale.isOverdue,
        )
        .fold<double>(
          0.0,
          (total, sale) =>
              total +
              sale.balance,
        );
  }

  //////////////////////////////////////////////////
  // ACTIVE LOANS
  //////////////////////////////////////////////////

  Future<int>
      getActiveLoans()
  async {

    final sales =
        await _getAllSales();

    return sales
        .where(
          (sale) =>
              sale.balance > 0,
        )
        .length;
  }

  //////////////////////////////////////////////////
  // CUSTOMERS WITH DEBT
  //////////////////////////////////////////////////

  Future<int>
      getCustomersWithDebt()
  async {

    final sales =
        await _getAllSales();

    final customers =
        <String>{};

    for (final sale in sales) {

      if (sale.balance > 0) {

        customers.add(
          sale.customerPhone,
        );
      }
    }

    return customers.length;
  }

  //////////////////////////////////////////////////
  // COLLECTIONS TODAY
  //////////////////////////////////////////////////

  Future<double>
      getCollectionsToday()
  async {

    final today =
        DateTime.now();

    double total = 0;

    final box =
        await CreditPaymentBoxService
            .openBox();

    for (final data
        in box.values) {

      final payment =
          CreditPaymentModel.fromMap(
        Map<String, dynamic>.from(
          data,
        ),
      );

      final date =
          payment.createdAt;

      final isToday =
          date.year ==
                  today.year &&
              date.month ==
                  today.month &&
              date.day ==
                  today.day;

      if (isToday) {

        total +=
            payment.amount;
      }
    }

    return total;
  }

  //////////////////////////////////////////////////
  // COLLECTIONS THIS MONTH
  //////////////////////////////////////////////////

  Future<double>
      getCollectionsThisMonth()
  async {

    final today =
        DateTime.now();

    double total = 0;

    final box =
        await CreditPaymentBoxService
            .openBox();

    for (final data
        in box.values) {

      final payment =
          CreditPaymentModel.fromMap(
        Map<String, dynamic>.from(
          data,
        ),
      );

      final date =
          payment.createdAt;

      final sameMonth =
          date.year ==
                  today.year &&
              date.month ==
                  today.month;

      if (sameMonth) {

        total +=
            payment.amount;
      }
    }

    return total;
  }
}

