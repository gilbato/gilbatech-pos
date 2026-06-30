import 'package:flutter/foundation.dart';

@immutable
class CustomerModel {
  //////////////////////////////////////////////////
  // PRIMARY
  //////////////////////////////////////////////////

  final String id;

  //////////////////////////////////////////////////
  // BASIC INFO
  //////////////////////////////////////////////////

  final String customerCode;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String address;

  //////////////////////////////////////////////////
  // ACCOUNT SETTINGS
  //////////////////////////////////////////////////

  final bool hasCreditAccount;
  final bool hasSmartBudgetAccount;
  final String accountMode;

  //////////////////////////////////////////////////
  // CREDIT
  //////////////////////////////////////////////////

  final double creditLimit;
  final double totalCredit;
  final double totalPaid;
  final double outstandingBalance;

  //////////////////////////////////////////////////
  // RISK
  //////////////////////////////////////////////////

  final bool isBlocked;
  final int overdueDays;
  final double riskScore;

final DateTime? lastCreditSaleDate;

final DateTime? lastPaymentDate;

final DateTime? lastApprovalDate;
  //////////////////////////////////////////////////
  // AUDIT
  //////////////////////////////////////////////////

final DateTime createdAt;

final DateTime? updatedAt;

final String createdBy;

final String? updatedBy;

 
  const CustomerModel({
  required this.id,
  required this.customerCode,
  required this.fullName,
  required this.phoneNumber,
  required this.email,
  required this.address,

  required this.hasCreditAccount,
  required this.hasSmartBudgetAccount,
  required this.accountMode,

  required this.creditLimit,
  required this.totalCredit,
  required this.totalPaid,
  required this.outstandingBalance,

  required this.isBlocked,
  required this.overdueDays,
  required this.riskScore,

  this.lastCreditSaleDate,
  this.lastPaymentDate,
  this.lastApprovalDate,

  required this.createdAt,
  this.updatedAt,

  this.createdBy = '',
  this.updatedBy,
});

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  bool get isHighRisk => riskScore >= 70;

  bool get hasDebt => outstandingBalance > 0;

  bool get hasOverdueDebt => overdueDays > 0;

  //////////////////////////////////////////////////
  // JSON
  //////////////////////////////////////////////////

  factory CustomerModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerModel(
      id: json['id'] ?? '',

      customerCode:
          json['customerCode'] ?? '',

      fullName:
          json['fullName'] ?? '',

      phoneNumber:
          json['phoneNumber'] ?? '',

      email:
          json['email'] ?? '',

      address:
          json['address'] ?? '',

      hasCreditAccount:
          json['hasCreditAccount'] ?? false,

      hasSmartBudgetAccount:
          json['hasSmartBudgetAccount'] ?? false,

      accountMode:
          json['accountMode'] ?? 'credit',

      creditLimit:
          (json['creditLimit'] ?? 0)
              .toDouble(),

      totalCredit:
          (json['totalCredit'] ?? 0)
              .toDouble(),

      totalPaid:
          (json['totalPaid'] ?? 0)
              .toDouble(),

      outstandingBalance:
          (json['outstandingBalance'] ?? 0)
              .toDouble(),

      isBlocked:
          json['isBlocked'] ?? false,

      overdueDays:
          json['overdueDays'] ?? 0,

      riskScore:
          (json['riskScore'] ?? 0)
              .toDouble(),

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

      'customerCode': customerCode,

      'fullName': fullName,

      'phoneNumber': phoneNumber,

      'email': email,

      'address': address,

      'hasCreditAccount':
          hasCreditAccount,

      'hasSmartBudgetAccount':
          hasSmartBudgetAccount,

      'accountMode': accountMode,

      'creditLimit': creditLimit,

      'totalCredit': totalCredit,

      'totalPaid': totalPaid,

      'outstandingBalance':
          outstandingBalance,

      'isBlocked': isBlocked,

      'overdueDays': overdueDays,

      'riskScore': riskScore,

      'createdAt':
          createdAt.toIso8601String(),
    };
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  CustomerModel copyWith({
    String? id,
    String? customerCode,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? address,

    bool? hasCreditAccount,
    bool? hasSmartBudgetAccount,
    String? accountMode,

    double? creditLimit,
    double? totalCredit,
    double? totalPaid,
    double? outstandingBalance,

    bool? isBlocked,
    int? overdueDays,
    double? riskScore,

    DateTime? createdAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,

      customerCode:
          customerCode ??
          this.customerCode,

      fullName:
          fullName ??
          this.fullName,

      phoneNumber:
          phoneNumber ??
          this.phoneNumber,

      email:
          email ?? this.email,

      address:
          address ?? this.address,

      hasCreditAccount:
          hasCreditAccount ??
          this.hasCreditAccount,

      hasSmartBudgetAccount:
          hasSmartBudgetAccount ??
          this.hasSmartBudgetAccount,

      accountMode:
          accountMode ??
          this.accountMode,

      creditLimit:
          creditLimit ??
          this.creditLimit,

      totalCredit:
          totalCredit ??
          this.totalCredit,

      totalPaid:
          totalPaid ??
          this.totalPaid,

      outstandingBalance:
          outstandingBalance ??
          this.outstandingBalance,

      isBlocked:
          isBlocked ??
          this.isBlocked,

      overdueDays:
          overdueDays ??
          this.overdueDays,

      riskScore:
          riskScore ??
          this.riskScore,

      createdAt:
          createdAt ??
          this.createdAt,
    );
  }
}