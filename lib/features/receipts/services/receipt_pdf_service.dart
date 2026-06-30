
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../settings/services/settings_service.dart';
import '../models/receipt_model.dart';

class ReceiptPdfService {
  ReceiptPdfService._();

  static Future<File> exportReceipt(
    ReceiptModel receipt,
  ) async {

    //////////////////////////////////////////////////
    // SETTINGS
    //////////////////////////////////////////////////

    final business =
        await SettingsService
            .getBusinessSettings();

    final currencySettings =
        await SettingsService
            .getCurrencySettings();

    final shopName =
        business['shopName'] ??
        'Gilbatech POS';

    final ownerName =
        business['ownerName'] ?? '';

    final address =
        business['address'] ?? '';

    final phone =
        business['phone'] ?? '';

    final email =
        business['email'] ?? '';

    final website =
        business['website'] ?? '';

    final taxNumber =
        business['taxNumber'] ?? '';

    final receiptFooter =
        business['receiptFooter'] ??
        'Thank you for shopping with us';

    final currencySymbol =
        currencySettings[
            'currencySymbol'] ??
        'TSh';

    String money(
      double amount,
    ) {
      return '$currencySymbol '
          '${NumberFormat(
            '#,##0.00',
          ).format(amount)}';
    }

    //////////////////////////////////////////////////
    // PAYMENT TOTALS
    //////////////////////////////////////////////////

    double paymentTotal(
      String method,
    ) {
      return receipt.payments
          .where(
            (p) =>
                p.method
                    .toUpperCase() ==
                method,
          )
          .fold<double>(
            0,
            (a, b) =>
                a + b.amount,
          );
    }

    final cashTotal =
        paymentTotal('CASH');

    final mobileTotal =
        paymentTotal(
      'MOBILE MONEY',
    );

    final cardTotal =
        paymentTotal('CARD');

    final bankTotal =
        paymentTotal('BANK');

    final creditTotal =
        paymentTotal('CREDIT');

    final totalPaid =
        cashTotal +
        mobileTotal +
        cardTotal +
        bankTotal;

    final balance =
        receipt.total -
        totalPaid;

    //////////////////////////////////////////////////
    // QR DATA
    //////////////////////////////////////////////////

    final qrData = '''
Receipt No: ${receipt.receiptNo}
Customer: ${receipt.customerName}
Cashier: ${receipt.cashier}
Date: ${DateFormat('dd/MM/yyyy HH:mm').format(receipt.createdAt)}
Total: ${money(receipt.total)}
''';

    //////////////////////////////////////////////////
    // PDF
    //////////////////////////////////////////////////

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat:
            PdfPageFormat.a4,
        margin:
            const pw.EdgeInsets.all(
          24,
        ),
        build: (context) => [

          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          pw.Center(
            child: pw.Column(
              children: [

                pw.Text(
                  shopName,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight:
                        pw.FontWeight
                            .bold,
                  ),
                ),

                if (ownerName
                    .isNotEmpty)
                  pw.Text(
                    ownerName,
                  ),

                if (address
                    .isNotEmpty)
                  pw.Text(
                    address,
                  ),

                if (phone
                    .isNotEmpty)
                  pw.Text(
                    phone,
                  ),

                if (email
                    .isNotEmpty)
                  pw.Text(
                    email,
                  ),

                if (taxNumber
                    .isNotEmpty)
                  pw.Text(
                    'TIN: $taxNumber',
                  ),

                pw.SizedBox(
                  height: 10,
                ),

                pw.Text(
                  'SALES RECEIPT',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight:
                        pw.FontWeight
                            .bold,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(
            height: 20,
          ),

          //////////////////////////////////////////////////
          // RECEIPT INFO
          //////////////////////////////////////////////////

          _pdfRow(
            'Receipt No',
            receipt.receiptNo,
          ),

          _pdfRow(
            'Date',
            DateFormat(
              'dd/MM/yyyy HH:mm',
            ).format(
              receipt.createdAt,
            ),
          ),

          _pdfRow(
            'Cashier',
            receipt.cashier,
          ),

          pw.Divider(),

          //////////////////////////////////////////////////
          // CUSTOMER
          //////////////////////////////////////////////////

          _pdfRow(
            'Customer',
            receipt.customerName,
          ),

          if (receipt
                  .customerPhone !=
              null)
            _pdfRow(
              'Phone',
              receipt
                  .customerPhone!,
            ),

          pw.SizedBox(
            height: 15,
          ),

          //////////////////////////////////////////////////
          // ITEMS
          //////////////////////////////////////////////////

          pw.TableHelper
              .fromTextArray(
            headers: const [
              'Item',
              'Qty',
              'Price',
              'Total',
            ],
            data: receipt.items
                .map(
                  (item) => [
                    item.productName,
                    item.quantity
                        .toString(),
                    money(
                      item.price,
                    ),
                    money(
                      item.total,
                    ),
                  ],
                )
                .toList(),
          ),

          pw.SizedBox(
            height: 15,
          ),

          //////////////////////////////////////////////////
          // TOTALS
          //////////////////////////////////////////////////

          _pdfRow(
            'Subtotal',
            money(
              receipt.subtotal,
            ),
          ),

          _pdfRow(
            'Tax',
            money(
              receipt.tax,
            ),
          ),

          _pdfRow(
            'Discount',
            money(
              receipt.discount,
            ),
          ),

          pw.Divider(),

          _pdfRow(
            'GRAND TOTAL',
            money(
              receipt.total,
            ),
            bold: true,
          ),

          pw.SizedBox(
            height: 20,
          ),

          //////////////////////////////////////////////////
          // PAYMENT SUMMARY
          //////////////////////////////////////////////////

          pw.Text(
            'PAYMENT SUMMARY',
            style: pw.TextStyle(
              fontWeight:
                  pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 8),

          if (cashTotal > 0)
            _pdfRow(
              'Cash',
              money(cashTotal),
            ),

          if (mobileTotal > 0)
            _pdfRow(
              'Mobile Money',
              money(
                mobileTotal,
              ),
            ),

          if (cardTotal > 0)
            _pdfRow(
              'Card',
              money(cardTotal),
            ),

          if (bankTotal > 0)
            _pdfRow(
              'Bank Transfer',
              money(bankTotal),
            ),

          if (creditTotal > 0)
            _pdfRow(
              'Credit',
              money(
                creditTotal,
              ),
            ),

          pw.Divider(),

          _pdfRow(
            'TOTAL PAID',
            money(totalPaid),
            bold: true,
          ),

          if (balance > 0)
            _pdfRow(
              'BALANCE',
              money(balance),
              bold: true,
            ),

         //////////////////////////////////////////////////
// CREDIT ALERT
//////////////////////////////////////////////////

if (balance > 0)
  pw.Container(
    margin:
        const pw.EdgeInsets.only(
      top: 12,
    ),

    padding:
        const pw.EdgeInsets.all(
      10,
    ),

    decoration:
        pw.BoxDecoration(
      border:
          pw.Border.all(
        width: 1.5,
      ),
    ),

    child: pw.Column(
      crossAxisAlignment:
          pw.CrossAxisAlignment.center,

      children: [

        pw.Text(
          'CREDIT SALE',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight:
                pw.FontWeight.bold,
          ),
        ),

        pw.SizedBox(
          height: 5,
        ),

        pw.Text(
          'Outstanding Balance',
          style: pw.TextStyle(
            fontWeight:
                pw.FontWeight.bold,
          ),
        ),

        pw.SizedBox(
          height: 3,
        ),

        pw.Text(
          money(balance),
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight:
                pw.FontWeight.bold,
          ),
        ),

      ],
    ),
  ),

pw.SizedBox(
  height: 20,
),

          //////////////////////////////////////////////////
          // QR
          //////////////////////////////////////////////////

          pw.Center(
            child: pw.Column(
              children: [

                pw.BarcodeWidget(
                  barcode:
                      pw.Barcode
                          .qrCode(),
                  data: qrData,
                  width: 100,
                  height: 100,
                ),

                pw.SizedBox(
                  height: 6,
                ),

                pw.Text(
                  'Scan to verify receipt',
                ),

                pw.Text(
                  receipt.receiptNo,
                ),

                if (website
                    .isNotEmpty)
                  pw.Text(
                    '$website/verify/${receipt.receiptNo}',
                  ),
              ],
            ),
          ),

          pw.SizedBox(
            height: 20,
          ),

          pw.Divider(),

          pw.Center(
            child: pw.Text(
              receiptFooter,
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    final directory =
        await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}/${receipt.receiptNo}.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    await OpenFilex.open(
      file.path,
    );

    return file;
  }

  static pw.Widget _pdfRow(
    String title,
    String value, {
    bool bold = false,
  }) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: pw.Row(
        mainAxisAlignment:
            pw.MainAxisAlignment
                .spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontWeight: bold
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: bold
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

