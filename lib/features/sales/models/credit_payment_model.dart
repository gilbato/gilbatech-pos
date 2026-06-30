
class CreditPaymentModel {

  //////////////////////////////////////////////////
  // IDENTIFICATION
  //////////////////////////////////////////////////

  final String id;

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  final String customerPhone;

  final String customerName;

  //////////////////////////////////////////////////
  // PAYMENT
  //////////////////////////////////////////////////

  final double amount;

  final String paymentMethod;

  final String reference;

  //////////////////////////////////////////////////
  // AUDIT
  //////////////////////////////////////////////////

  final String cashierId;

  final String cashierName;

  //////////////////////////////////////////////////
  // DATE
  //////////////////////////////////////////////////

  final DateTime createdAt;

  const CreditPaymentModel({

    required this.id,

    required this.customerPhone,

    required this.customerName,

    required this.amount,

    required this.paymentMethod,

    required this.reference,

    required this.cashierId,

    required this.cashierName,

    required this.createdAt,

  });

  Map<String, dynamic> toMap() {

    return {

      'id': id,

      'customerPhone': customerPhone,

      'customerName': customerName,

      'amount': amount,

      'paymentMethod': paymentMethod,

      'reference': reference,

      'cashierId': cashierId,

      'cashierName': cashierName,

      'createdAt':
          createdAt
              .millisecondsSinceEpoch,
    };
  }

  factory CreditPaymentModel.fromMap(
    Map<dynamic, dynamic> map,
  ) {

    return CreditPaymentModel(

      id:
          map['id']
              ?.toString() ??
          '',

      customerPhone:
          map['customerPhone']
              ?.toString() ??
          '',

      customerName:
          map['customerName']
              ?.toString() ??
          '',

      amount:
          (map['amount'] as num?)
                  ?.toDouble() ??
              0,

      paymentMethod:
          map['paymentMethod']
              ?.toString() ??
          'Cash',

      reference:
          map['reference']
              ?.toString() ??
          '',

      cashierId:
          map['cashierId']
              ?.toString() ??
          '',

      cashierName:
          map['cashierName']
              ?.toString() ??
          '',

      createdAt:
          DateTime
              .fromMillisecondsSinceEpoch(
        map['createdAt'] ?? 0,
      ),
    );
  }
}

