import 'package:flutter/foundation.dart';

@immutable
class CustomerActivityModel {

  //////////////////////////////////////////////////
  // PRIMARY
  //////////////////////////////////////////////////

  final String id;

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  final String customerId;

  //////////////////////////////////////////////////
  // ACTIVITY
  //////////////////////////////////////////////////

  final String type;

  final String title;

  final String description;

  final double amount;

  //////////////////////////////////////////////////
  // CREDIT AUDIT
  //////////////////////////////////////////////////

  final String? approvedBy;

  final String? receiptNumber;

  final String? saleId;

  final double? outstandingBefore;

  final double? outstandingAfter;

  final double? creditLimit;

  final String? riskLevel;

  final DateTime? dueDate;

  //////////////////////////////////////////////////
  // AUDIT
  //////////////////////////////////////////////////

  final DateTime createdAt;

  const CustomerActivityModel({
    required this.id,
    required this.customerId,
    required this.type,
    required this.title,
    required this.description,
    required this.amount,
    required this.createdAt,

    this.approvedBy,
    this.receiptNumber,
    this.saleId,
    this.outstandingBefore,
    this.outstandingAfter,
    this.creditLimit,
    this.riskLevel,
    this.dueDate,
  });

  //////////////////////////////////////////////////
  // JSON
  //////////////////////////////////////////////////

  factory CustomerActivityModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerActivityModel(
      id: json['id'] ?? '',

      customerId:
          json['customerId'] ?? '',

      type:
          json['type'] ?? '',

      title:
          json['title'] ?? '',

      description:
          json['description'] ?? '',

      amount:
          (json['amount'] ?? 0)
              .toDouble(),

      approvedBy:
          json['approvedBy'],

      receiptNumber:
          json['receiptNumber'],

      saleId:
          json['saleId'],

      outstandingBefore:
          json['outstandingBefore']
              ?.toDouble(),

      outstandingAfter:
          json['outstandingAfter']
              ?.toDouble(),

      creditLimit:
          json['creditLimit']
              ?.toDouble(),

      riskLevel:
          json['riskLevel'],

      dueDate:
          json['dueDate'] != null
              ? DateTime.tryParse(
                  json['dueDate'],
                )
              : null,

      createdAt:
          DateTime.tryParse(
                json['createdAt'] ?? '',
              ) ??
              DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'type': type,
      'title': title,
      'description': description,
      'amount': amount,

      'approvedBy':
          approvedBy,

      'receiptNumber':
          receiptNumber,

      'saleId':
          saleId,

      'outstandingBefore':
          outstandingBefore,

      'outstandingAfter':
          outstandingAfter,

      'creditLimit':
          creditLimit,

      'riskLevel':
          riskLevel,

      'dueDate':
          dueDate
              ?.toIso8601String(),

      'createdAt':
          createdAt
              .toIso8601String(),
    };
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  CustomerActivityModel copyWith({
    String? id,
    String? customerId,
    String? type,
    String? title,
    String? description,
    double? amount,
    String? approvedBy,
    String? receiptNumber,
    String? saleId,
    double? outstandingBefore,
    double? outstandingAfter,
    double? creditLimit,
    String? riskLevel,
    DateTime? dueDate,
    DateTime? createdAt,
  }) {
    return CustomerActivityModel(
      id: id ?? this.id,

      customerId:
          customerId ??
          this.customerId,

      type:
          type ?? this.type,

      title:
          title ?? this.title,

      description:
          description ??
          this.description,

      amount:
          amount ?? this.amount,

      approvedBy:
          approvedBy ??
          this.approvedBy,

      receiptNumber:
          receiptNumber ??
          this.receiptNumber,

      saleId:
          saleId ??
          this.saleId,

      outstandingBefore:
          outstandingBefore ??
          this.outstandingBefore,

      outstandingAfter:
          outstandingAfter ??
          this.outstandingAfter,

      creditLimit:
          creditLimit ??
          this.creditLimit,

      riskLevel:
          riskLevel ??
          this.riskLevel,

      dueDate:
          dueDate ??
          this.dueDate,

      createdAt:
          createdAt ??
          this.createdAt,
    );
  }
}