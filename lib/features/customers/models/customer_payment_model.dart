import 'package:flutter/foundation.dart';

@immutable
class CustomerPaymentModel {
  final String id;

  final String customerId;
  final String customerName;

  final double amount;

  final String paymentMethod;
  final String reference;

  final String notes;

  final DateTime paymentDate;

  const CustomerPaymentModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.amount,
    required this.paymentMethod,
    required this.reference,
    required this.notes,
    required this.paymentDate,
  });

  //////////////////////////////////////////////////
  // JSON
  //////////////////////////////////////////////////

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'reference': reference,
      'notes': notes,
      'paymentDate':
          paymentDate.toIso8601String(),
    };
  }

  factory CustomerPaymentModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerPaymentModel(
      id: json['id'] ?? '',
      customerId:
          json['customerId'] ?? '',
      customerName:
          json['customerName'] ?? '',
      amount:
          (json['amount'] ?? 0)
              .toDouble(),
      paymentMethod:
          json['paymentMethod'] ?? '',
      reference:
          json['reference'] ?? '',
      notes: json['notes'] ?? '',
      paymentDate: DateTime.parse(
        json['paymentDate'],
      ),
    );
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  CustomerPaymentModel copyWith({
    String? id,
    String? customerId,
    String? customerName,
    double? amount,
    String? paymentMethod,
    String? reference,
    String? notes,
    DateTime? paymentDate,
  }) {
    return CustomerPaymentModel(
      id: id ?? this.id,
      customerId:
          customerId ??
          this.customerId,
      customerName:
          customerName ??
          this.customerName,
      amount:
          amount ?? this.amount,
      paymentMethod:
          paymentMethod ??
          this.paymentMethod,
      reference:
          reference ??
          this.reference,
      notes:
          notes ?? this.notes,
      paymentDate:
          paymentDate ??
          this.paymentDate,
    );
  }
}