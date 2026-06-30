import 'package:flutter/foundation.dart';

@immutable
class CustomerStatementEntryModel {
  final String id;

  final String customerId;

  final String type;

  final String reference;

  final String description;

  final String notes;

  final double debit;
  final double credit;

  final double balance;

  final DateTime createdAt;

  const CustomerStatementEntryModel({
    required this.id,
    required this.customerId,
    required this.type,
    required this.reference,
    required this.description,
    required this.notes,
    required this.debit,
    required this.credit,
    required this.balance,
    required this.createdAt,
  });
}