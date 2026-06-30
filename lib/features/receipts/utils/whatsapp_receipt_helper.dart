
import '../models/receipt_model.dart';
import '../../settings/services/settings_service.dart';
import 'package:intl/intl.dart';
import '../../settings/services/currency_settings_service.dart';

class WhatsAppReceiptHelper {
  WhatsAppReceiptHelper._();

  //////////////////////////////////////////////////
  // GENERATE RECEIPT
  //////////////////////////////////////////////////

  static Future<String> generate(
    ReceiptModel receipt,
  ) async {

    //////////////////////////////////////////////////
    // SETTINGS
    //////////////////////////////////////////////////

    final settings =
        await SettingsService
            .getBusinessSettings();

    final String shopName =
        settings['shopName']
                ?.toString() ??
            'POS SYSTEM';

    final String address =
        settings['address']
                ?.toString() ??
            '';

    final String phone =
        settings['phone']
                ?.toString() ??
            '';

    final String email =
        settings['email']
                ?.toString() ??
            '';

    final String website =
        settings['website']
                ?.toString() ??
            '';

    final String slogan =
        settings['companySlogan']
                ?.toString() ??
            '';

    final String header =
        settings['receiptHeader']
                ?.toString() ??
            'SALES RECEIPT';

    final String footer =
        settings['receiptFooter']
                ?.toString() ??
            'Thank you for shopping with us';
    //////////////////////////////////////////////////
// CURRENCY
//////////////////////////////////////////////////

final currencySettings =
    await CurrencySettingsService
        .getCurrencySettings();

final String currencySymbol =
    currencySettings[
        'currencySymbol'
    ] ??
    'TSh';

String money(
  double value,
) {
  return '$currencySymbol '
      '${NumberFormat(
        '#,##0.00',
      ).format(value)}';
}


    //////////////////////////////////////////////////
    // BUILD MESSAGE
    //////////////////////////////////////////////////

    final buffer =
        StringBuffer();

    //////////////////////////////////////////////////
    // HEADER
    //////////////////////////////////////////////////

    buffer.writeln(
      '🏢 $shopName',
    );

    if (slogan.isNotEmpty) {
      buffer.writeln(
        slogan,
      );
    }

    if (address.isNotEmpty) {
      buffer.writeln(
        address,
      );
    }

    if (phone.isNotEmpty) {
      buffer.writeln(
        phone,
      );
    }

    if (email.isNotEmpty) {
      buffer.writeln(
        email,
      );
    }

    if (website.isNotEmpty) {
      buffer.writeln(
        website,
      );
    }

    buffer.writeln(
      '━━━━━━━━━━━━━━━━━━',
    );

    buffer.writeln(
      header,
    );

    buffer.writeln(
      '━━━━━━━━━━━━━━━━━━',
    );

    //////////////////////////////////////////////////
    // RECEIPT INFO
    //////////////////////////////////////////////////

    buffer.writeln(
      'Receipt No: '
      '${receipt.receiptNo}',
    );

    buffer.writeln(
      'Date: '
      '${DateFormat("dd-MM-yyyy HH:mm").format(receipt.createdAt)}',
    );

    buffer.writeln(
      'Customer: '
      '${receipt.customerDisplayName}',
    );

    buffer.writeln(
      'Cashier: '
      '${receipt.cashierName}',
    );

    buffer.writeln('');

    //////////////////////////////////////////////////
    // ITEMS
    //////////////////////////////////////////////////

    buffer.writeln(
      'ITEMS',
    );

    buffer.writeln(
      '━━━━━━━━━━━━━━━━━━',
    );

    for (final item
        in receipt.items) {

      buffer.writeln(
        item.productName,
      );

      buffer.writeln(
        '${item.quantity} x '
'${money(item.price)}'
' = '
'${money(item.total)}',
      );

      buffer.writeln('');
    }

    //////////////////////////////////////////////////
    // TOTALS
    //////////////////////////////////////////////////

    buffer.writeln(
      '━━━━━━━━━━━━━━━━━━',
    );

    buffer.writeln(
      'Subtotal: '
      '${money(receipt.subtotal)}',
    );

    buffer.writeln(
      'Tax: '
      '${money(receipt.tax)}',
    );

    buffer.writeln(
      'Discount: '
      '${money(receipt.discount)}',
    );

    buffer.writeln(
      'TOTAL: '
      '${money(receipt.total)}',
    );

    //////////////////////////////////////////////////
// PAYMENTS
//////////////////////////////////////////////////

if (receipt.payments.isNotEmpty) {

  buffer.writeln('');

  buffer.writeln(
    'PAYMENTS',
  );

  buffer.writeln(
    '━━━━━━━━━━━━━━━━━━',
  );

  double totalPaid = 0;

  for (final payment
      in receipt.payments) {

    totalPaid +=
        payment.amount;

    buffer.writeln(
      '${payment.method.toUpperCase()}: '
      '${money(payment.amount)}',
    );
  }

  //////////////////////////////////////////////////
  // TOTAL PAID
  //////////////////////////////////////////////////

  buffer.writeln('');

  buffer.writeln(
    'TOTAL PAID: '
    '${money(totalPaid)}',
  );

  //////////////////////////////////////////////////
  // BALANCE
  //////////////////////////////////////////////////

  if (receipt.balance > 0) {

    buffer.writeln('');

    buffer.writeln(
      '━━━━━━━━━━━━━━━━━━',
    );

    buffer.writeln(
      'CREDIT SALE',
    );

    buffer.writeln('');

    buffer.writeln(
      'Outstanding Balance:',
    );

    buffer.writeln(
      money(
        receipt.balance,
      ),
    );

    buffer.writeln(
      '━━━━━━━━━━━━━━━━━━',
    );
  }
}
    //////////////////////////////////////////////////
    // CHANGE
    //////////////////////////////////////////////////

    if (receipt.change >
        0) {

      buffer.writeln(
        'Change: '
        '${money(receipt.change)}',
      );
    }

    //////////////////////////////////////////////////
    // FOOTER
    //////////////////////////////////////////////////

    buffer.writeln('');

    buffer.writeln(
      '━━━━━━━━━━━━━━━━━━',
    );

    buffer.writeln(
      footer,
    );

    return buffer.toString();
  }
}

