import 'refund_item_model.dart';

class RefundRequestModel {
  //////////////////////////////////////////////////
  // SALE
  //////////////////////////////////////////////////

  final String saleId;
  final String receiptNumber;
  final bool reverseCustomerCredit;

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  final String customerId;
  final String customerName;
  final String customerPhone;

  //////////////////////////////////////////////////
  // CASHIER
  //////////////////////////////////////////////////

  final String cashierId;
  final String cashierName;
  final String cashierRole;

  //////////////////////////////////////////////////
  // APPROVAL
  //////////////////////////////////////////////////

  final bool approved;
  final String approvedBy;

  //////////////////////////////////////////////////
  // REFUND
  //////////////////////////////////////////////////

  final String reason;

  final List<RefundItemModel> items;

  //////////////////////////////////////////////////
// DATE
//////////////////////////////////////////////////

final DateTime createdAt;

const RefundRequestModel({
  required this.saleId,
  required this.receiptNumber,
  required this.customerId,
  required this.customerName,
  required this.customerPhone,
  required this.cashierId,
  required this.cashierName,
  required this.cashierRole,
  required this.reason,
  required this.items,
  required this.createdAt,

  this.approved = false,
  this.approvedBy = '',

  //////////////////////////////////////////////////
  // CREDIT
  //////////////////////////////////////////////////

  this.reverseCustomerCredit = true,
});
  //////////////////////////////////////////////////
  // TOTAL REFUND
  //////////////////////////////////////////////////

  double get refundAmount =>
      items.fold(
        0,
        (sum, item) =>
            sum + item.refundValue,
      );

  //////////////////////////////////////////////////
  // COST
  //////////////////////////////////////////////////

  double get refundCost =>
      items.fold(
        0,
        (sum, item) =>
            sum + item.refundCost,
      );

  //////////////////////////////////////////////////
  // PROFIT
  //////////////////////////////////////////////////

  double get refundProfit =>
      items.fold(
        0,
        (sum, item) =>
            sum + item.refundProfit,
      );

  //////////////////////////////////////////////////
  // QUANTITY
  //////////////////////////////////////////////////

  int get totalItems =>
      items.fold(
        0,
        (sum, item) =>
            sum + item.refundQuantity,
      );

  //////////////////////////////////////////////////
  // INVENTORY
  //////////////////////////////////////////////////

  bool get restoreInventory =>
      items.any(
        (item) =>
            item.restoreInventory,
      );

  //////////////////////////////////////////////////
  // MAP
  //////////////////////////////////////////////////

  Map<String, dynamic> toMap() {
    return {
      'saleId': saleId,
      'receiptNumber': receiptNumber,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'cashierId': cashierId,
      'cashierName': cashierName,
      'cashierRole': cashierRole,
      'approved': approved,
      'approvedBy': approvedBy,
      'reason': reason,
      'createdAt':
          createdAt.toIso8601String(),
      'items':
          items
              .map(
                (e) => e.toMap(),
              )
              .toList(),
    };
  }

  factory RefundRequestModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return RefundRequestModel(
      saleId:
          map['saleId'] ?? '',
      receiptNumber:
          map['receiptNumber'] ?? '',
      customerId:
          map['customerId'] ?? '',
      customerName:
          map['customerName'] ?? '',
      customerPhone:
          map['customerPhone'] ?? '',
      cashierId:
          map['cashierId'] ?? '',
      cashierName:
          map['cashierName'] ?? '',
      cashierRole:
          map['cashierRole'] ?? '',
      approved:
          map['approved'] ?? false,
      approvedBy:
          map['approvedBy'] ?? '',
      reason:
          map['reason'] ?? '',
      createdAt:
          DateTime.parse(
        map['createdAt'],
      ),
      items:
          (map['items'] as List)
              .map(
                (e) =>
                    RefundItemModel.fromMap(
                  Map<String, dynamic>.from(
                    e,
                  ),
                ),
              )
              .toList(),
    );
  }
}