import 'package:flutter/foundation.dart';

@immutable
class SmartBudgetTransactionModel {
//////////////////////////////////////////////////
// PRIMARY
//////////////////////////////////////////////////

final String id;

final String accountId;

final String accountNumber;

//////////////////////////////////////////////////
// CUSTOMER
//////////////////////////////////////////////////

final String customerId;

final String customerName;

//////////////////////////////////////////////////
// TRANSACTION
//////////////////////////////////////////////////

final String transactionType;

final double amount;

final double balanceBefore;

final double balanceAfter;

//////////////////////////////////////////////////
// REFERENCE
//////////////////////////////////////////////////

final String referenceNumber;

final String notes;

//////////////////////////////////////////////////
// USER
//////////////////////////////////////////////////

final String performedBy;

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

final DateTime transactionDate;

const SmartBudgetTransactionModel({
required this.id,
required this.accountId,
required this.accountNumber,


required this.customerId,
required this.customerName,

required this.transactionType,
required this.amount,
required this.balanceBefore,
required this.balanceAfter,

required this.referenceNumber,
required this.notes,

required this.performedBy,

required this.transactionDate,


});

//////////////////////////////////////////////////
// JSON
//////////////////////////////////////////////////

factory SmartBudgetTransactionModel.fromJson(
Map<String, dynamic> json,
) {
return SmartBudgetTransactionModel(
id: json['id'] ?? '',


  accountId:
      json['accountId'] ?? '',

  accountNumber:
      json['accountNumber'] ?? '',

  customerId:
      json['customerId'] ?? '',

  customerName:
      json['customerName'] ?? '',

  transactionType:
      json['transactionType'] ?? '',

  amount:
      (json['amount'] ?? 0)
          .toDouble(),

  balanceBefore:
      (json['balanceBefore'] ?? 0)
          .toDouble(),

  balanceAfter:
      (json['balanceAfter'] ?? 0)
          .toDouble(),

  referenceNumber:
      json['referenceNumber'] ?? '',

  notes:
      json['notes'] ?? '',

  performedBy:
      json['performedBy'] ?? '',

  transactionDate:
      DateTime.tryParse(
            json['transactionDate'] ?? '',
          ) ??
          DateTime.now(),
);


}

Map<String, dynamic> toJson() {
return {
'id': id,


  'accountId': accountId,

  'accountNumber':
      accountNumber,

  'customerId':
      customerId,

  'customerName':
      customerName,

  'transactionType':
      transactionType,

  'amount':
      amount,

  'balanceBefore':
      balanceBefore,

  'balanceAfter':
      balanceAfter,

  'referenceNumber':
      referenceNumber,

  'notes':
      notes,

  'performedBy':
      performedBy,

  'transactionDate':
      transactionDate
          .toIso8601String(),
};


}

//////////////////////////////////////////////////
// COPY WITH
//////////////////////////////////////////////////

SmartBudgetTransactionModel copyWith({
String? id,
String? accountId,
String? accountNumber,


String? customerId,
String? customerName,

String? transactionType,
double? amount,

double? balanceBefore,
double? balanceAfter,

String? referenceNumber,
String? notes,

String? performedBy,

DateTime? transactionDate,


}) {
return SmartBudgetTransactionModel(
id: id ?? this.id,


  accountId:
      accountId ?? this.accountId,

  accountNumber:
      accountNumber ??
      this.accountNumber,

  customerId:
      customerId ??
      this.customerId,

  customerName:
      customerName ??
      this.customerName,

  transactionType:
      transactionType ??
      this.transactionType,

  amount:
      amount ?? this.amount,

  balanceBefore:
      balanceBefore ??
      this.balanceBefore,

  balanceAfter:
      balanceAfter ??
      this.balanceAfter,

  referenceNumber:
      referenceNumber ??
      this.referenceNumber,

  notes:
      notes ?? this.notes,

  performedBy:
      performedBy ??
      this.performedBy,

  transactionDate:
      transactionDate ??
      this.transactionDate,
);


}
}
