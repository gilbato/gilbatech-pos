import '../models/sale_model.dart';

class ReceiptFormatter {

  ReceiptFormatter._();

  static Future<String>
  generateFromSale(
    SaleModel sale,
  ) async {

    final buffer =
    StringBuffer();

    buffer.writeln(
      '================================',
    );

    buffer.writeln(
      'GILBATECH POS',
    );

    buffer.writeln(
      'SALES RECEIPT',
    );

    buffer.writeln(
      '================================',
    );

    buffer.writeln(
      'Receipt: ${sale.receiptNumber}',
    );

    buffer.writeln(
      'Cashier: ${sale.cashierName}',
    );

    buffer.writeln(
      'Customer: ${sale.customerName.isEmpty ? "Walk-in Customer" : sale.customerName}',
    );

    buffer.writeln(
      'Payment: ${sale.paymentMethod}',
    );

    buffer.writeln(
      'TOTAL: ${sale.total}',
    );

    if(
      sale.balance>0
    ){

      buffer.writeln(
        'BALANCE: ${sale.balance}',
      );

    }

    buffer.writeln(
      '================================',
    );

    return buffer.toString();

  }

}