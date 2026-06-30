import '../models/payment_model.dart';
import '../models/sale_model.dart';

import 'payment_mapper_service.dart';
import 'sales_creation_service.dart';

class CheckoutSaleService {
  const CheckoutSaleService();

  final PaymentMapperService mapper =
      const PaymentMapperService();

  Future<SaleModel> create({
    //////////////////////////////////////////////////
    // PAYMENTS
    //////////////////////////////////////////////////

    required List<PaymentModel>
        payments,

    //////////////////////////////////////////////////
    // CASHIER
    //////////////////////////////////////////////////

    required String cashierId,
    required String cashierName,
    required String cashierRole,

    //////////////////////////////////////////////////
    // CUSTOMER
    //////////////////////////////////////////////////

    required String customerId,
    required String customerName,
    required String customerPhone,

    //////////////////////////////////////////////////
    // TOTALS
    //////////////////////////////////////////////////

    required double subtotal,
    required double discountAmount,
    required double taxAmount,
    required double grandTotal,

    required double profit,
    required int totalItems,

    //////////////////////////////////////////////////
    // CART
    //////////////////////////////////////////////////

    required List<Map<String, dynamic>>
        cartItems,

    //////////////////////////////////////////////////
    // CREDIT
    //////////////////////////////////////////////////

    DateTime? dueDate,
  }) async {
    //////////////////////////////////////////////////
    // PAYMENT BREAKDOWN
    //////////////////////////////////////////////////

    final cashAmount =
        mapper.cash(payments);

    final mobileAmount =
        mapper.mobile(payments);

    final bankAmount =
        mapper.bank(payments);

    final cardAmount =
        mapper.card(payments);

    final creditAmount =
        mapper.credit(payments);

    //////////////////////////////////////////////////
    // SALE CREATION
    //////////////////////////////////////////////////

    return SalesCreationService
        .createSale(
      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId: cashierId,
      cashierName: cashierName,
      cashierRole: cashierRole,

      //////////////////////////////////////////////////
      // TOTALS
      //////////////////////////////////////////////////

      total: grandTotal,
      subtotal: subtotal,

      taxAmount: taxAmount,
      discountAmount:
          discountAmount,

      profit: profit,
      totalItems: totalItems,

      //////////////////////////////////////////////////
      // PAYMENT
      //////////////////////////////////////////////////

      paymentMethod: 'MULTI',
      paymentStatus: 'completed',

      cashAmount: cashAmount,
      mobileAmount: mobileAmount,
      bankAmount: bankAmount,
      cardAmount: cardAmount,

      creditAmount:
          creditAmount,

      amountPaid:
          cashAmount +
              mobileAmount +
              bankAmount +
              cardAmount,

      balance: creditAmount,

      isCreditSale:
          creditAmount > 0,

      //////////////////////////////////////////////////
      // CUSTOMER
      //////////////////////////////////////////////////

      customerId: customerId,
      customerName: customerName,
      customerPhone:
          customerPhone,

      //////////////////////////////////////////////////
      // CREDIT
      //////////////////////////////////////////////////

      dueDate: dueDate,

      //////////////////////////////////////////////////
      // CART
      //////////////////////////////////////////////////

      cartItems: cartItems,
    );
  }
}