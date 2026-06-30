import 'dart:async';

import 'package:uuid/uuid.dart';

//////////////////////////////////////////////////
// INVENTORY
//////////////////////////////////////////////////

import '../../inventory/services/inventory_transaction_service.dart';
import '../../inventory/services/stock_validation_service.dart';

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

import '../../products/services/product_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../models/payment_model.dart';
import '../models/sale_model.dart';
import 'sales_service.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';

//////////////////////////////////////////////////
// RECEIPTS
//////////////////////////////////////////////////

import '../../receipts/services/receipt_share_service.dart';

class SalesTransactionService {
  SalesTransactionService._();

  //////////////////////////////////////////////////
  // UUID
  //////////////////////////////////////////////////

  static const Uuid _uuid = Uuid();

  //////////////////////////////////////////////////
  // PROCESSING LOCK
  //////////////////////////////////////////////////

  static bool _processing = false;

  //////////////////////////////////////////////////
  // TIMEOUT
  //////////////////////////////////////////////////

  static const Duration timeout = Duration(
    seconds: 45,
  );

  //////////////////////////////////////////////////
  // DUPLICATE CACHE
  //////////////////////////////////////////////////

  static final Set<String> _processedTransactions = {};

  //////////////////////////////////////////////////
  // SAFE STRING
  //////////////////////////////////////////////////

  static String safeString(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  //////////////////////////////////////////////////
  // SAFE INT
  //////////////////////////////////////////////////

  static int safeInt(dynamic value) {
    if (value == null) return 0;

    if (value is int) {
      return value;
    }

    return int.tryParse(
          value.toString(),
        ) ??
        0;
  }

  //////////////////////////////////////////////////
  // PROCESS SALE
  //////////////////////////////////////////////////

  static Future<SaleModel> processSale({
    required String cashierId,
    required String cashierName,
    required String cashierRole,

    required double subtotal,
    required double taxAmount,
    required double discountAmount,
    required double total,

    required double profit,
    required int totalItems,

    required List<Map<String, dynamic>> cartItems,
    required List<PaymentModel> payments,

    String paymentStatus = 'paid',
  

    String customerId = '',
    String customerName = '',
    String customerPhone = '',

    bool isCreditSale = false,
    DateTime? dueDate,

    String notes = '',
  }) async {
    if (_processing) {
      throw Exception(
        'Another sale is already being processed.',
      );
    }

    _processing = true;

    final String transactionId = _uuid.v4();

    try {
      //////////////////////////////////////////////////
      // VALIDATION
      //////////////////////////////////////////////////

      if (cartItems.isEmpty) {
        throw Exception('Cart is empty.');
      }

      if (total <= 0) {
        throw Exception('Invalid total.');
      }

      if (payments.isEmpty) {
        throw Exception('No payment entered.');
      }

      if (_processedTransactions.contains(
        transactionId,
      )) {
        throw Exception(
          'Duplicate transaction detected.',
        );
      }

 //////////////////////////////////////////////////
// PAYMENT TOTALS
//////////////////////////////////////////////////

final double cashAmount = payments
.where(
(p) => p.method == PaymentMethod.cash,
)
.fold(
0.0,
(sum, p) => sum + p.amount,
);

final double mobileAmount = payments
.where(
(p) =>
p.method ==
PaymentMethod.mobileMoney,
)
.fold(
0.0,
(sum, p) => sum + p.amount,
);

final double bankAmount = payments
.where(
(p) => p.method == PaymentMethod.bank,
)
.fold(
0.0,
(sum, p) => sum + p.amount,
);

final double cardAmount = payments
.where(
(p) => p.method == PaymentMethod.card,
)
.fold(
0.0,
(sum, p) => sum + p.amount,
);


//////////////////////////////////////////////////
// ACTUAL MONEY RECEIVED
// CREDIT IS NOT MONEY RECEIVED
//////////////////////////////////////////////////

final double amountPaid =
cashAmount +
mobileAmount +
bankAmount +
cardAmount;

//////////////////////////////////////////////////
// CUSTOMER DEBT
//////////////////////////////////////////////////

final double balance =
total > amountPaid
? total - amountPaid
: 0;

//////////////////////////////////////////////////
// CREDIT STATUS
//////////////////////////////////////////////////

final bool actualCreditSale =
balance > 0;

final double actualCreditAmount =
actualCreditSale
? balance
: 0;

//////////////////////////////////////////////////
// PAYMENT METHODS
//////////////////////////////////////////////////

final String paymentMethod = payments
.map(
(p) => p.displayName,
)
.toSet()
.join(', ');

//////////////////////////////////////////////////
// STOCK VALIDATION
//////////////////////////////////////////////////

for (final item in cartItems) {
final String productId =
safeString(
item['productId'],
);

final int quantity =
safeInt(
item['quantity'],
);

final product =
await ProductService
.getProductById(
productId,
);

if (product == null) {
throw Exception(
'Product not found.',
);
}

final bool valid =
StockValidationService
.canSell(
availableStock:
product.stock,
requestedQuantity:
quantity,
);

if (!valid) {
throw Exception(
'Insufficient stock for ${product.name}',
);
}
}

//////////////////////////////////////////////////
// DEDUCT STOCK
//////////////////////////////////////////////////

for (final item in cartItems) {
await InventoryTransactionService
.deductStockFromMap(
item: item,
cashierId: cashierId,
referenceId: transactionId,
transactionId: transactionId,
);
}

//////////////////////////////////////////////////
// CREATE SALE
//////////////////////////////////////////////////

final SaleModel sale =
await Future.any([
SalesService.createSale(
cashierId: cashierId,
cashierName: cashierName,
cashierRole: cashierRole,


subtotal: subtotal,
taxAmount: taxAmount,
discountAmount: discountAmount,
total: total,

profit: profit,
totalItems: totalItems,

paymentMethod: paymentMethod,
paymentStatus: paymentStatus,

cashAmount: cashAmount,
mobileAmount: mobileAmount,
bankAmount: bankAmount,
cardAmount: cardAmount,

creditAmount:
    actualCreditAmount,

amountPaid: amountPaid,
balance: balance,

isCreditSale:
    actualCreditSale ||
    isCreditSale,

dueDate: dueDate,
customerId: customerId,

customerName:
    customerName,
customerPhone:
    customerPhone,

cartItems: cartItems,

notes: notes,


),

Future.delayed(
timeout,
() => throw TimeoutException(
'Sale timeout',
),
),
]);

_processedTransactions.add(
transactionId,
);



      //////////////////////////////////////////////////
      // AUDIT LOG
      //////////////////////////////////////////////////

      await AuditLogService.logAction(
        userId: cashierId,
        userName: cashierName,
        userRole: cashierRole,
        action: 'SALE_COMPLETED',
        module: 'sales',
        description:
            'Sale ${sale.receiptNumber}',
        entityType: 'sale',
        entityId: sale.id,
        entityName:
            sale.receiptNumber,
        referenceId:
            sale.receiptNumber,
        metadata: {
          'subtotal': subtotal,
          'tax': taxAmount,
          'discount':
              discountAmount,
          'total': total,
          'payment':
              paymentMethod,
          'customer':
              customerName,
        },
      );

      //////////////////////////////////////////////////
      // SHARE RECEIPT
      //////////////////////////////////////////////////

      if (customerPhone
          .trim()
          .isNotEmpty) {
        try {
          await ReceiptShareService
              .shareSaleReceipt(
            sale: sale,
          );
        } catch (_) {}
      }

      return sale;
    } catch (e) {
      //////////////////////////////////////////////////
      // ROLLBACK
      //////////////////////////////////////////////////

      try {
        for (final item in cartItems) {
          await InventoryTransactionService
              .restoreStockFromMap(
            item,
          );
        }
      } catch (_) {}

      rethrow;
    } finally {
      _processing = false;
    }
  }

  //////////////////////////////////////////////////
  // GET TRANSACTIONS
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getTransactions() async {
    return await SalesService.getSales();
  }
}