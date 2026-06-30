import 'package:flutter/foundation.dart';

@immutable
class SmartBudgetAccountModel {
//////////////////////////////////////////////////
// PRIMARY
//////////////////////////////////////////////////

final String id;
final String accountNumber;

//////////////////////////////////////////////////
// CUSTOMER
//////////////////////////////////////////////////

final String customerId;
final String customerName;
final String customerPhone;

final String? guardianName;
final String? guardianPhone;

final DateTime? lastTransactionDate;
final DateTime? expiryDate;

final String purpose;

//////////////////////////////////////////////////
// ACCOUNT
//////////////////////////////////////////////////

final String accountType;
final bool isActive;

//////////////////////////////////////////////////
// BALANCES
//////////////////////////////////////////////////

final double balance;
final double totalDeposited;
final double totalSpent;
final bool autoTopUpEnabled;
final double autoTopUpAmount;

//////////////////////////////////////////////////
// LIMITS
//////////////////////////////////////////////////

final double dailyLimit;
final double monthlyLimit;
final double todaySpent;
final double currentMonthSpent;



final double autoTopUpThreshold;

//////////////////////////////////////////////////
// CARD
//////////////////////////////////////////////////

final String cardNumber;
final String qrCode;

final DateTime createdAt;
//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////
const SmartBudgetAccountModel({
  required this.id,
  required this.accountNumber,

  required this.customerId,
  required this.customerName,
  required this.customerPhone,

  this.guardianName,
  this.guardianPhone,

  this.lastTransactionDate,
  this.expiryDate,

  required this.purpose,

  this.autoTopUpEnabled = false,
  this.autoTopUpAmount = 0.0,
  this.autoTopUpThreshold = 0.0,

  required this.accountType,
  required this.isActive,

  required this.balance,
  required this.totalDeposited,
  required this.totalSpent,

  required this.dailyLimit,
  required this.monthlyLimit,
  required this.todaySpent,
  required this.currentMonthSpent,

  required this.cardNumber,
  required this.qrCode,

  required this.createdAt,
});


//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

String get accountStatus {
  if (!isActive) {
    return 'SUSPENDED';
  }

  if (isExpired) {
    return 'EXPIRED';
  }

  if (balance <= 0) {
    return 'NO FUNDS';
  }

  if (dailyLimitReached) {
    return 'DAILY LIMIT REACHED';
  }

  if (monthlyLimitReached) {
    return 'MONTHLY LIMIT REACHED';
  }

  return 'ACTIVE';
}

bool get hasBalance =>
    balance > 0;

bool get isSuspended =>
    !isActive;

bool get dailyLimitReached =>
    todaySpent >= dailyLimit;

bool get monthlyLimitReached =>
    currentMonthSpent >= monthlyLimit;

bool get isExpired =>
    expiryDate != null &&
    expiryDate!.isBefore(
      DateTime.now(),
    );

bool get eligibleForPOSPayment =>
    isActive &&
    !isExpired &&
    balance > 0 &&
    !dailyLimitReached &&
    !monthlyLimitReached;

bool get canSpend =>
    eligibleForPOSPayment;

double get remainingBalance =>
    balance;

double get remainingDailyLimit =>
    (dailyLimit - todaySpent)
        .clamp(
          0.0,
          double.infinity,
        );

double get remainingMonthlyLimit =>
    (monthlyLimit - currentMonthSpent)
        .clamp(
          0.0,
          double.infinity,
        );

double get spendingPercentage {
  if (totalDeposited <= 0) {
    return 0;
  }

  return (totalSpent / totalDeposited) * 100;
}

bool get needsAutoTopUp =>
    autoTopUpEnabled &&
    balance <= autoTopUpAmount;

bool canSpendAmount(double amount) {
  if (!isActive) return false;

  if (isExpired) return false;

  if (amount <= 0) return false;

  if (balance < amount) return false;

  if ((todaySpent + amount) > dailyLimit) {
    return false;
  }

  if ((currentMonthSpent + amount) > monthlyLimit) {
    return false;
  }

  return true;
}
//////////////////////////////////////////////////
// JSON
//////////////////////////////////////////////////

factory SmartBudgetAccountModel.fromJson(
  Map<String, dynamic> json,
) {
  return SmartBudgetAccountModel(
    id: json['id'] ?? '',

    accountNumber:
        json['accountNumber'] ?? '',

    customerId:
        json['customerId'] ?? '',

    customerName:
        json['customerName'] ?? '',

    customerPhone:
        json['customerPhone'] ?? '',

    guardianName:
        json['guardianName'] as String?,

    guardianPhone:
        json['guardianPhone'] as String?,

    lastTransactionDate:
        json['lastTransactionDate'] != null
            ? DateTime.tryParse(
                json['lastTransactionDate']
                    .toString(),
              )
            : null,

    expiryDate:
        json['expiryDate'] != null
            ? DateTime.tryParse(
                json['expiryDate']
                    .toString(),
              )
            : null,

    purpose:
        json['purpose'] ?? '',

    autoTopUpEnabled:
        json['autoTopUpEnabled'] ?? false,

    autoTopUpAmount:
        (json['autoTopUpAmount'] ?? 0)
            .toDouble(),

    autoTopUpThreshold:
    (json['autoTopUpThreshold'] ?? 0)
        .toDouble(),        

    accountType:
        json['accountType'] ?? '',

    isActive:
        json['isActive'] ?? true,

    balance:
        (json['balance'] ?? 0)
            .toDouble(),

    totalDeposited:
        (json['totalDeposited'] ?? 0)
            .toDouble(),

    totalSpent:
        (json['totalSpent'] ?? 0)
            .toDouble(),

    dailyLimit:
        (json['dailyLimit'] ?? 0)
            .toDouble(),

    monthlyLimit:
        (json['monthlyLimit'] ?? 0)
            .toDouble(),

    todaySpent:
        (json['todaySpent'] ?? 0)
            .toDouble(),

    currentMonthSpent:
        (json['currentMonthSpent'] ?? 0)
            .toDouble(),

    cardNumber:
        json['cardNumber'] ?? '',

    qrCode:
        json['qrCode'] ?? '',

    createdAt:
        DateTime.tryParse(
              json['createdAt']
                      ?.toString() ??
                  '',
            ) ??
            DateTime.now(),
  );
}

Map<String, dynamic> toJson() {
  return {
    'id': id,

    'accountNumber':
        accountNumber,

    'customerId':
        customerId,

    'customerName':
        customerName,

    'customerPhone':
        customerPhone,

    'guardianName':
        guardianName,

    'guardianPhone':
        guardianPhone,

    'lastTransactionDate':
        lastTransactionDate
            ?.toIso8601String(),

    'expiryDate':
        expiryDate
            ?.toIso8601String(),

    'purpose':
        purpose,

    'autoTopUpEnabled':
        autoTopUpEnabled,

    'autoTopUpAmount':
        autoTopUpAmount,

    'autoTopUpThreshold':
    autoTopUpThreshold,    

    'accountType':
        accountType,

    'isActive':
        isActive,

    'balance':
        balance,

    'totalDeposited':
        totalDeposited,

    'totalSpent':
        totalSpent,

    'dailyLimit':
        dailyLimit,

    'monthlyLimit':
        monthlyLimit,

    'todaySpent':
        todaySpent,

    'currentMonthSpent':
        currentMonthSpent,

    'cardNumber':
        cardNumber,

    'qrCode':
        qrCode,

    'createdAt':
        createdAt.toIso8601String(),
  };
}
//////////////////////////////////////////////////
// COPY WITH
//////////////////////////////////////////////////

SmartBudgetAccountModel copyWith({
  String? id,
  String? accountNumber,

  String? customerId,
  String? customerName,
  String? customerPhone,

  String? guardianName,
  String? guardianPhone,

  DateTime? lastTransactionDate,
  DateTime? expiryDate,

  String? purpose,

  String? accountType,
  bool? isActive,

  double? balance,
  double? totalDeposited,
  double? totalSpent,

  double? dailyLimit,
  double? monthlyLimit,

  double? todaySpent,
  double? currentMonthSpent,

  bool? autoTopUpEnabled,
  double? autoTopUpAmount,
  double? autoTopUpThreshold,

  String? cardNumber,
  String? qrCode,

  DateTime? createdAt,
}) {
  return SmartBudgetAccountModel(
    id: id ?? this.id,

    accountNumber:
        accountNumber ??
        this.accountNumber,

    customerId:
        customerId ??
        this.customerId,

    customerName:
        customerName ??
        this.customerName,

    customerPhone:
        customerPhone ??
        this.customerPhone,

    guardianName:
        guardianName ??
        this.guardianName,

    guardianPhone:
        guardianPhone ??
        this.guardianPhone,

    lastTransactionDate:
        lastTransactionDate ??
        this.lastTransactionDate,

    expiryDate:
        expiryDate ??
        this.expiryDate,

    purpose:
        purpose ??
        this.purpose,

    accountType:
        accountType ??
        this.accountType,

    isActive:
        isActive ??
        this.isActive,

    balance:
        balance ??
        this.balance,

    totalDeposited:
        totalDeposited ??
        this.totalDeposited,

    totalSpent:
        totalSpent ??
        this.totalSpent,

    dailyLimit:
        dailyLimit ??
        this.dailyLimit,

    monthlyLimit:
        monthlyLimit ??
        this.monthlyLimit,

    todaySpent:
        todaySpent ??
        this.todaySpent,

    currentMonthSpent:
        currentMonthSpent ??
        this.currentMonthSpent,

    autoTopUpEnabled:
        autoTopUpEnabled ??
        this.autoTopUpEnabled,

    autoTopUpAmount:
        autoTopUpAmount ??
        this.autoTopUpAmount,
    
    autoTopUpThreshold:
    autoTopUpThreshold ??
    this.autoTopUpThreshold,


    cardNumber:
        cardNumber ??
        this.cardNumber,

    qrCode:
        qrCode ??
        this.qrCode,

    createdAt:
        createdAt ??
        this.createdAt,
  );
}
}
