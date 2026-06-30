
import '../models/sale_model.dart';

import 'sales_box_service.dart';

class CreditAgingModel {

  final double current;

  final double days1To30;

  final double days31To60;

  final double days61To90;

  final double days90Plus;

  const CreditAgingModel({

    required this.current,

    required this.days1To30,

    required this.days31To60,

    required this.days61To90,

    required this.days90Plus,
  });

  double get total {

    return current +
        days1To30 +
        days31To60 +
        days61To90 +
        days90Plus;
  }
}

class CreditAgingService {

  //////////////////////////////////////////////////
  // AGING REPORT
  //////////////////////////////////////////////////

  Future<CreditAgingModel>
      generateReport()
  async {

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

    double current = 0;
    double days1To30 = 0;
    double days31To60 = 0;
    double days61To90 = 0;
    double days90Plus = 0;

    final now =
        DateTime.now();

    for (final sale in sales) {

      final age =
          now
              .difference(
                sale.createdAt,
              )
              .inDays;

      if (age <= 0) {

        current +=
            sale.balance;

      } else if (age <= 30) {

        days1To30 +=
            sale.balance;

      } else if (age <= 60) {

        days31To60 +=
            sale.balance;

      } else if (age <= 90) {

        days61To90 +=
            sale.balance;

      } else {

        days90Plus +=
            sale.balance;
      }
    }

    return CreditAgingModel(

      current:
          current,

      days1To30:
          days1To30,

      days31To60:
          days31To60,

      days61To90:
          days61To90,

      days90Plus:
          days90Plus,
    );
  }
}

