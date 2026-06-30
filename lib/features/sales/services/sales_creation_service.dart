import '../../customers/services/customer_service.dart';

import '../models/sale_model.dart';
import 'sales_box_service.dart';
import 'sales_helper_service.dart';
import '../../customers/services/customer_activity_logger.dart';

class SalesCreationService {
  SalesCreationService._();

  static Future<SaleModel> createSale({
    //////////////////////////////////////////////////
    // CASHIER
    //////////////////////////////////////////////////

    required String cashierId,
    required String cashierName,
    required String cashierRole,

    //////////////////////////////////////////////////
    // TOTALS
    //////////////////////////////////////////////////

    required double total,
    required double subtotal,
    required double profit,
    required int totalItems,

    double taxAmount = 0,
    double discountAmount = 0,
 //////////////////////////////////////////////////
// PAYMENT
//////////////////////////////////////////////////

required String paymentMethod,
required String paymentStatus,

double cashAmount = 0,
double mobileAmount = 0,
double bankAmount = 0,
double cardAmount = 0,

double creditAmount = 0,
double amountPaid = 0,
double balance = 0,

    //////////////////////////////////////////////////
    // CUSTOMER
    //////////////////////////////////////////////////

    String customerId = '',
    String customerName = '',
    String customerPhone = '',

    //////////////////////////////////////////////////
// CREDIT
//////////////////////////////////////////////////

bool isCreditSale = false,
DateTime? dueDate,
    //////////////////////////////////////////////////
    // TRANSACTION
    //////////////////////////////////////////////////

    String transactionReference = '',
    String transactionStatus = 'completed',

    //////////////////////////////////////////////////
    // HOLD
    //////////////////////////////////////////////////

    bool isHeld = false,
    String holdReference = '',

    //////////////////////////////////////////////////
    // NOTES
    //////////////////////////////////////////////////

    String notes = '',

    //////////////////////////////////////////////////
    // CART
    //////////////////////////////////////////////////

    required List<Map<String, dynamic>> cartItems,
  }) async {
    final box =
        await SalesBoxService.openBox();

    final safeCart =
        SalesHelperService
            .sanitizeCartItems(
      cartItems,
    );

    //////////////////////////////////////////////////
    // PAYMENT RECONCILIATION
    //////////////////////////////////////////////////
final calculatedAmountPaid =
    amountPaid > 0
        ? amountPaid
        : cashAmount +
            mobileAmount +
            bankAmount +
            cardAmount;

final calculatedBalance =
    balance > 0
        ? balance
        : (total - calculatedAmountPaid);

final finalBalance =
    calculatedBalance > 0
        ? calculatedBalance
        : 0.0;

final finalCreditAmount =
    creditAmount > 0
        ? creditAmount
        : finalBalance;

final finalIsCreditSale =
    isCreditSale ||
    finalCreditAmount > 0;

    //////////////////////////////////////////////////
    // BUILD SALE
    //////////////////////////////////////////////////

    final sale = SaleModel(
      id: SalesBoxService
          .generateSaleId(),

      receiptNumber:
          SalesBoxService
              .generateReceiptNumber(),

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId: cashierId,
      cashierName: cashierName,
      cashierRole: cashierRole,

      //////////////////////////////////////////////////
      // DEVICE
      //////////////////////////////////////////////////

      deviceId: 'LOCAL_DEVICE',

      //////////////////////////////////////////////////
      // CUSTOMER
      //////////////////////////////////////////////////

      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,

      //////////////////////////////////////////////////
      // TOTALS
      //////////////////////////////////////////////////

      total: total,
      subtotal: subtotal,
      taxAmount: taxAmount,
      discountAmount:
          discountAmount,
      profit: profit,
      totalItems: totalItems,

      //////////////////////////////////////////////////
      // PAYMENT
      //////////////////////////////////////////////////

      paymentMethod:
          paymentMethod,

      paymentStatus:
          paymentStatus,

      cashAmount: cashAmount,
      mobileAmount:
          mobileAmount,
      bankAmount:
          bankAmount,
      cardAmount:
          cardAmount,

      creditAmount:
    finalCreditAmount,

amountPaid:
    calculatedAmountPaid,

balance:
    finalBalance,

isCreditSale:
    finalIsCreditSale,

creditStatus:
    finalIsCreditSale
        ? 'pending'
        : 'paid',

      dueDate: dueDate,

      //////////////////////////////////////////////////
      // TRANSACTION
      //////////////////////////////////////////////////

      transactionReference:
          transactionReference,

      transactionStatus:
          transactionStatus,

      //////////////////////////////////////////////////
      // HOLD
      //////////////////////////////////////////////////

      isHeld: isHeld,

      holdReference:
          holdReference,

      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      isRefunded: false,
      refundedAmount: 0,
      refundReference: '',

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      cartItems: safeCart,

      //////////////////////////////////////////////////
      // FLAGS
      //////////////////////////////////////////////////

      isCompleted: !isHeld,
      isVoided: false,

      managerApproved: false,
      approvedBy: '',

      //////////////////////////////////////////////////
      // NOTES
      //////////////////////////////////////////////////

      notes: notes,

      //////////////////////////////////////////////////
      // DATES
      //////////////////////////////////////////////////

      createdAt:
          DateTime.now(),

      updatedAt:
          DateTime.now(),

      completedAt:
          isHeld
              ? null
              : DateTime.now(),

      voidedAt: null,
      refundedAt: null,
    );

    //////////////////////////////////////////////////
    // SAVE SALE
    //////////////////////////////////////////////////

    await box.put(
      sale.id,
      sale.toMap(),
    );

    await box.flush();

    //////////////////////////////////////////////////
    // UPDATE CUSTOMER CREDIT
    //////////////////////////////////////////////////
if (finalIsCreditSale &&
    customerId.isNotEmpty &&
    finalCreditAmount > 0) {
      await CustomerService
          .addCreditDebt(
        customerId: customerId,
        amount:
            finalCreditAmount,
      );
    }
    
    //////////////////////////////////////////////////
// CREDIT ACTIVITY LOG
//////////////////////////////////////////////////

if (finalIsCreditSale &&
    customerId.isNotEmpty &&
    finalCreditAmount > 0) {

  final customer =
      await CustomerService
          .getCustomerById(
    customerId,
  );

  if (customer != null) {

    final outstandingAfter =
        customer.outstandingBalance;

    final outstandingBefore =
        outstandingAfter -
        finalCreditAmount;

    await CustomerActivityLogger
        .creditSale(
      customerId: customerId,

      amount:
          finalCreditAmount,

      approvedBy:
          sale.approvedBy.isEmpty
              ? 'Manager'
              : sale.approvedBy,

      receiptNumber:
          sale.receiptNumber,

      saleId:
          sale.id,

      outstandingBefore:
          outstandingBefore,

      outstandingAfter:
          outstandingAfter,

      creditLimit:
          customer.creditLimit,

      riskLevel:
          customer.isBlocked
              ? 'BLOCKED'
              : customer.outstandingBalance >=
                      customer.creditLimit
                  ? 'HIGH'
                  : customer.outstandingBalance >=
                          customer.creditLimit *
                              0.70
                      ? 'MEDIUM'
                      : 'LOW',

      dueDate:
          sale.dueDate,
    );
  }
}

    return sale;
  }
}