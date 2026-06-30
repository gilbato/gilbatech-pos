import '../models/credit_payment_model.dart';

import 'credit_payment_box_service.dart';

class CollectionPerformanceModel {

  final double todayCollections;

  final double weekCollections;

  final double monthCollections;

  final int paymentCount;

  final double averagePayment;

  const CollectionPerformanceModel({

    required this.todayCollections,

    required this.weekCollections,

    required this.monthCollections,

    required this.paymentCount,

    required this.averagePayment,
  });
}

class CollectionPerformanceService {

  //////////////////////////////////////////////////
  // REPORT
  //////////////////////////////////////////////////

  Future<CollectionPerformanceModel>
      generateReport()
  async {

    final box =
        await CreditPaymentBoxService
            .openBox();

    final now =
        DateTime.now();

    double today = 0;

    double week = 0;

    double month = 0;

    int count = 0;

    for (final data
        in box.values) {

      final payment =
          CreditPaymentModel.fromMap(
        Map<String, dynamic>.from(
          data,
        ),
      );

      count++;

      final paymentDate =
          payment.createdAt;

      //////////////////////////////////////////////////
      // TODAY
      //////////////////////////////////////////////////

      final isToday =
          paymentDate.year ==
                  now.year &&
              paymentDate.month ==
                  now.month &&
              paymentDate.day ==
                  now.day;

      if (isToday) {

        today +=
            payment.amount;
      }

      //////////////////////////////////////////////////
      // THIS WEEK
      //////////////////////////////////////////////////

      final daysDifference =
          now
              .difference(
                paymentDate,
              )
              .inDays;

      if (daysDifference <= 7) {

        week +=
            payment.amount;
      }

      //////////////////////////////////////////////////
      // THIS MONTH
      //////////////////////////////////////////////////

      final sameMonth =
          paymentDate.year ==
                  now.year &&
              paymentDate.month ==
                  now.month;

      if (sameMonth) {

        month +=
            payment.amount;
      }
    }

    return CollectionPerformanceModel(

      todayCollections:
          today,

      weekCollections:
          week,

      monthCollections:
          month,

      paymentCount:
          count,

      averagePayment:
          count == 0
              ? 0
              : month / count,
    );
  }
}