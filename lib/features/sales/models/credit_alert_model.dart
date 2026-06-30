class CreditAlertModel {

  final String customerName;

  final String customerPhone;

  final String alertType;

  final String message;

  final DateTime createdAt;

  const CreditAlertModel({

    required this.customerName,

    required this.customerPhone,

    required this.alertType,

    required this.message,

    required this.createdAt,
  });
}