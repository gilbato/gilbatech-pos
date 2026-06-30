import '../models/customer_activity_model.dart';
import '../models/customer_activity_types.dart';
import 'customer_activity_service.dart';

class CustomerActivityLogger {
  CustomerActivityLogger._();

  //////////////////////////////////////////////////
  // LOG
  //////////////////////////////////////////////////

  static Future<void> log({
    required String customerId,
    required String type,
    required String title,
    required String description,

    double amount = 0,

    String? approvedBy,
    String? receiptNumber,
    String? saleId,

    double? outstandingBefore,
    double? outstandingAfter,
    double? creditLimit,

    String? riskLevel,

    DateTime? dueDate,
  }) async {

    await CustomerActivityService
        .addActivity(

      CustomerActivityModel(

        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),

        customerId: customerId,

        type: type,

        title: title,

        description: description,

        amount: amount,

        approvedBy: approvedBy,
        receiptNumber: receiptNumber,
        saleId: saleId,

        outstandingBefore:
            outstandingBefore,

        outstandingAfter:
            outstandingAfter,

        creditLimit:
            creditLimit,

        riskLevel:
            riskLevel,

        dueDate:
            dueDate,

        createdAt:
            DateTime.now(),
      ),
    );
  }

  //////////////////////////////////////////////////
  // PAYMENT
  //////////////////////////////////////////////////

  static Future<void> payment({
    required String customerId,
    required double amount,
  }) async {

    await log(
      customerId: customerId,
      type: CustomerActivityTypes.payment,
      title: 'Payment Received',
      description:
          'Customer payment recorded',
      amount: amount,
    );
  }

  //////////////////////////////////////////////////
// CREDIT SALE
//////////////////////////////////////////////////

static Future<void> creditSale({
  required String customerId,
  required double amount,

  String? approvedBy,
  String? receiptNumber,
  String? saleId,

  double? outstandingBefore,
  double? outstandingAfter,
  double? creditLimit,

  String? riskLevel,
  DateTime? dueDate,
}) async {

  await CustomerActivityService
      .addActivity(
    CustomerActivityModel(
      id: DateTime.now()
          .microsecondsSinceEpoch
          .toString(),

      customerId: customerId,

      //////////////////////////////////////////////////
      // ACTIVITY
      //////////////////////////////////////////////////

      type:
          CustomerActivityTypes
              .creditSale,

      title:
          'Credit Sale',

      description:
          'Credit issued to customer',

      amount: amount,

      //////////////////////////////////////////////////
      // CREDIT AUDIT
      //////////////////////////////////////////////////

      approvedBy:
          approvedBy,

      receiptNumber:
          receiptNumber,

      saleId:
          saleId,

      outstandingBefore:
          outstandingBefore,

      outstandingAfter:
          outstandingAfter,

      creditLimit:
          creditLimit,

      riskLevel:
          riskLevel,

      dueDate:
          dueDate,

      //////////////////////////////////////////////////
      // DATE
      //////////////////////////////////////////////////

      createdAt:
          DateTime.now(),
    ),
  );
}

  //////////////////////////////////////////////////
  // BLOCK
  //////////////////////////////////////////////////

  static Future<void> blocked({
    required String customerId,
  }) async {

    await log(
      customerId: customerId,
      type:
          CustomerActivityTypes.blocked,
      title: 'Customer Blocked',
      description:
          'Customer account blocked',
    );
  }

  //////////////////////////////////////////////////
// UNBLOCK
//////////////////////////////////////////////////

static Future<void> unblocked({
  required String customerId,
}) async {
  await log(
    customerId: customerId,
    type: CustomerActivityTypes.unblocked,
    title: 'Customer Unblocked',
    description: 'Customer account restored',
  );
}

//////////////////////////////////////////////////
// REFUND
//////////////////////////////////////////////////

static Future<void> refund({
  required String customerId,
  required double amount,

  String? receiptNumber,
  String? saleId,
  String? approvedBy,

  double? outstandingBefore,
  double? outstandingAfter,
}) async {
  await log(
    customerId: customerId,
    type: CustomerActivityTypes.refund,
    title: 'Refund Processed',
    description: 'Customer refund processed',

    amount: amount,

    receiptNumber: receiptNumber,
    saleId: saleId,
    approvedBy: approvedBy,

    outstandingBefore: outstandingBefore,
    outstandingAfter: outstandingAfter,
  );
}
}