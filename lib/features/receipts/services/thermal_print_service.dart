
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/receipt_model.dart';
import '../models/receipt_item_model.dart';

class ThermalPrintService {
  ThermalPrintService._();

  //////////////////////////////////////////////////
  // PRINTER
  //////////////////////////////////////////////////

  static final BlueThermalPrinter _printer =
      BlueThermalPrinter.instance;

  static const int normal = 0;
  static const int medium = 1;
  static const int large = 2;
  static const int extraLarge = 3;

  //////////////////////////////////////////////////
  // DEVICES
  //////////////////////////////////////////////////

  static Future<List<BluetoothDevice>>
      getDevices() async {
    try {
      return await _printer
          .getBondedDevices();
    } catch (e) {
      debugPrint(
        '[THERMAL DEVICES] $e',
      );
      return [];
    }
  }

  //////////////////////////////////////////////////
  // CONNECTION
  //////////////////////////////////////////////////

  static Future<bool>
      isConnected() async {
    try {
      return await _printer
              .isConnected ==
          true;
    } catch (e) {
      debugPrint(
        '[THERMAL STATUS] $e',
      );
      return false;
    }
  }

  static Future<bool> connect(
    BluetoothDevice device,
  ) async {
    try {
      if (await isConnected()) {
        return true;
      }

      await _printer.connect(
        device,
      );

      await Future.delayed(
        const Duration(
          seconds: 2,
        ),
      );

      return await isConnected();
    } catch (e) {
      debugPrint(
        '[THERMAL CONNECT] $e',
      );
      return false;
    }
  }

  static Future<void>
      disconnect() async {
    try {
      if (!await isConnected()) {
        return;
      }

      await _printer.disconnect();
    } catch (e) {
      debugPrint(
        '[THERMAL DISCONNECT] $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  static Future<String>
      connectionStatus() async {
    return await isConnected()
        ? 'Connected'
        : 'Disconnected';
  }

  //////////////////////////////////////////////////
  // FORMATTERS
  //////////////////////////////////////////////////

  static String money(
    double value,
    String symbol,
  ) {
    return NumberFormat(
      '$symbol #,##0.00',
    ).format(
      value,
    );
  }

  static String line([
    int width = 32,
  ]) {
    return '-' * width;
  }

  static String center(
    String text,
    int width,
  ) {
    if (text.length >= width) {
      return text;
    }

    final left =
        ((width - text.length) / 2)
            .floor();

    return (' ' * left) + text;
  }

  //////////////////////////////////////////////////
  // TEST PRINT
  //////////////////////////////////////////////////

  static Future<bool>
      printTest() async {
    try {
      if (!await isConnected()) {
        return false;
      }

      final business =
          await SettingsService
              .getBusinessSettings();

      _printer.printNewLine();

      _printer.printCustom(
        business['shopName'] ??
            'Gilbatech POS',
        extraLarge,
        1,
      );

      _printer.printCustom(
        'THERMAL TEST',
        large,
        1,
      );

      _printer.printNewLine();

      _printer.printCustom(
        DateTime.now().toString(),
        normal,
        0,
      );

      _printer.printCustom(
        'Printer Connected',
        medium,
        0,
      );

      _printer.printNewLine();

      _printer.printCustom(
        business['receiptFooter'] ??
            'Thank You',
        medium,
        1,
      );

      _printer.printNewLine();
      _printer.paperCut();

      return true;
    } catch (e) {
      debugPrint(
        '[THERMAL TEST] $e',
      );
      return false;
    }
  }

  //////////////////////////////////////////////////
  // MAIN RECEIPT
  //////////////////////////////////////////////////

  static Future<bool>
      printReceiptModel(
    ReceiptModel receipt,
  ) async {
    try {
      if (!await isConnected()) {
        return false;
      }

      final business =
          await SettingsService
              .getBusinessSettings();

      final currency =
          await SettingsService
              .getCurrencySettings();

      final symbol =
          currency[
                  'currencySymbol']
              ?.toString() ??
          'TSh';

      //////////////////////////////////////////////////
      // HEADER
      //////////////////////////////////////////////////

      _printer.printNewLine();

      _printer.printCustom(
        business['shopName']
                ?.toString() ??
            'Gilbatech POS',
        extraLarge,
        1,
      );

      if ((business['address'] ?? '')
          .toString()
          .trim()
          .isNotEmpty) {
        _printer.printCustom(
          business['address']
              .toString(),
          normal,
          1,
        );
      }

      if ((business['phone'] ?? '')
          .toString()
          .trim()
          .isNotEmpty) {
        _printer.printCustom(
          business['phone']
              .toString(),
          normal,
          1,
        );
      }

      if ((business['vatNumber'] ??
              '')
          .toString()
          .trim()
          .isNotEmpty) {
        _printer.printCustom(
          'VAT: ${business['vatNumber']}',
          normal,
          1,
        );
      }

      _printer.printCustom(
        line(),
        normal,
        1,
      );

      //////////////////////////////////////////////////
      // RECEIPT INFO
      //////////////////////////////////////////////////

      _printer.printLeftRight(
        'Receipt',
        receipt.receiptNo,
        normal,
      );

      _printer.printLeftRight(
        'Cashier',
        receipt.cashierName,
        normal,
      );

      _printer.printLeftRight(
        'Date',
        DateFormat(
          'yyyy-MM-dd HH:mm',
        ).format(
          receipt.createdAt,
        ),
        normal,
      );

      _printer.printLeftRight(
        'Customer',
        receipt.customerDisplayName,
        normal,
      );

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      _printer.printCustom(
        line(),
        normal,
        1,
      );

      for (final ReceiptItemModel item
          in receipt.items) {
        _printer.printCustom(
          item.productName,
          medium,
          0,
        );

        _printer.printLeftRight(
          '${item.quantity} x ${item.price.toStringAsFixed(2)}',
          item.total
              .toStringAsFixed(2),
          normal,
        );
      }

      //////////////////////////////////////////////////
      // TOTALS
      //////////////////////////////////////////////////

      _printer.printCustom(
        line(),
        normal,
        1,
      );

      _printer.printLeftRight(
        'Subtotal',
        money(
          receipt.subtotal,
          symbol,
        ),
        normal,
      );

      _printer.printLeftRight(
        'Tax',
        money(
          receipt.tax,
          symbol,
        ),
        normal,
      );

      _printer.printLeftRight(
        'Discount',
        money(
          receipt.discount,
          symbol,
        ),
        normal,
      );

      _printer.printLeftRight(
        'GRAND TOTAL',
        money(
          receipt.total,
          symbol,
        ),
        large,
      );

      //////////////////////////////////////////////////
      // PAYMENTS
      //////////////////////////////////////////////////

      _printer.printCustom(
        line(),
        normal,
        1,
      );

      _printer.printCustom(
        'PAYMENTS',
        medium,
        1,
      );

      for (final payment
          in receipt.payments) {
        _printer.printLeftRight(
          payment.method,
          money(
            payment.amount,
            symbol,
          ),
          normal,
        );
      }

      _printer.printLeftRight(
        'Amount Paid',
        money(
          receipt.amountPaid,
          symbol,
        ),
        medium,
      );

      if (receipt.hasChange) {
        _printer.printLeftRight(
          'Change',
          money(
            receipt.change,
            symbol,
          ),
          medium,
        );
      }

      if (receipt.hasBalance) {
        _printer.printLeftRight(
          'Balance',
          money(
            receipt.balance,
            symbol,
          ),
          medium,
        );
      }

      //////////////////////////////////////////////////
      // CREDIT SALE
      //////////////////////////////////////////////////

      if (receipt.isCreditSale) {
        _printer.printCustom(
          line(),
          normal,
          1,
        );

        _printer.printCustom(
          'CREDIT SALE',
          large,
          1,
        );

        if (receipt.dueDate !=
            null) {
          _printer.printCustom(
            'Due: ${DateFormat('yyyy-MM-dd').format(receipt.dueDate!)}',
            medium,
            1,
          );
        }
      }

      //////////////////////////////////////////////////
      // QR CODE
      //////////////////////////////////////////////////

      final verificationUrl =
          business[
                  'qrVerificationUrl']
              ?.toString() ??
          '';

      if (verificationUrl
          .trim()
          .isNotEmpty) {
        _printer.printNewLine();

        _printer.printQRcode(
          '$verificationUrl/${receipt.receiptNo}',
          200,
          200,
          1,
        );

        _printer.printCustom(
          'Scan To Verify',
          normal,
          1,
        );
      }

      //////////////////////////////////////////////////
      // FOOTER
      //////////////////////////////////////////////////

      _printer.printNewLine();

      _printer.printCustom(
        business['receiptFooter']
                ?.toString() ??
            'Thank you for shopping with us',
        medium,
        1,
      );

      _printer.printNewLine();
      _printer.printNewLine();

      _printer.paperCut();

      return true;
    } catch (e) {
      debugPrint(
        '[THERMAL RECEIPT] $e',
      );
      return false;
    }
  }

  //////////////////////////////////////////////////
  // REPRINT
  //////////////////////////////////////////////////

  static Future<bool>
      reprintReceipt(
    ReceiptModel receipt,
  ) async {
    return printReceiptModel(
      receipt,
    );
  }

  //////////////////////////////////////////////////
  // REFUND RECEIPT
  //////////////////////////////////////////////////

  static Future<bool>
      printRefundReceipt(
    ReceiptModel receipt,
  ) async {
    try {
      if (!await isConnected()) {
        return false;
      }

      _printer.printCustom(
        'REFUND RECEIPT',
        extraLarge,
        1,
      );

      _printer.printCustom(
        receipt.receiptNo,
        medium,
        1,
      );

      _printer.printCustom(
        'Amount: ${receipt.total}',
        medium,
        1,
      );

      _printer.paperCut();

      return true;
    } catch (e) {
      debugPrint(
        '[REFUND PRINT] $e',
      );
      return false;
    }
  }

  //////////////////////////////////////////////////
  // KITCHEN RECEIPT
  //////////////////////////////////////////////////

  static Future<bool>
      printKitchenReceipt(
    ReceiptModel receipt,
  ) async {
    try {
      if (!await isConnected()) {
        return false;
      }

      _printer.printCustom(
        'KITCHEN ORDER',
        extraLarge,
        1,
      );

      for (final item
          in receipt.items) {
        _printer.printCustom(
          '${item.quantity} x ${item.productName}',
          medium,
          0,
        );
      }

      _printer.paperCut();

      return true;
    } catch (e) {
      debugPrint(
        '[KITCHEN PRINT] $e',
      );
      return false;
    }
  }
}

