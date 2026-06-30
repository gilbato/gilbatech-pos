import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/customer_model.dart';
import '../models/customer_payment_model.dart';

class CustomerPaymentReceiptService {
  CustomerPaymentReceiptService._();

  //////////////////////////////////////////////////
  // GENERATE RECEIPT
  //////////////////////////////////////////////////

  static Future<File> generateReceipt({
    required CustomerModel customer,
    required CustomerPaymentModel payment,

    String companyName =
        'Gilbatech POS',

    String companyAddress =
        'Head Office',

    String cashier =
        'System User',
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,

        build: (context) {
          return pw.Column(
            crossAxisAlignment:
                pw.CrossAxisAlignment.start,

            children: [
              //////////////////////////////////////////////////
              // HEADER
              //////////////////////////////////////////////////

              pw.Center(
                child: pw.Text(
                  companyName,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight:
                        pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 5),

              pw.Center(
                child: pw.Text(
                  companyAddress,
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Center(
                child: pw.Text(
                  'CUSTOMER PAYMENT RECEIPT',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight:
                        pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.Divider(),

              //////////////////////////////////////////////////
              // RECEIPT INFO
              //////////////////////////////////////////////////

              _row(
                'Receipt No',
                payment.id,
              ),

              _row(
                'Payment Date',
                payment.paymentDate
                    .toString(),
              ),

              _row(
                'Cashier',
                cashier,
              ),

              pw.SizedBox(height: 15),

              //////////////////////////////////////////////////
              // CUSTOMER
              //////////////////////////////////////////////////

              pw.Text(
                'Customer Information',
                style: pw.TextStyle(
                  fontWeight:
                      pw.FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              pw.SizedBox(height: 8),

              _row(
                'Customer Code',
                customer.customerCode,
              ),

              _row(
                'Customer Name',
                customer.fullName,
              ),

              _row(
                'Phone',
                customer.phoneNumber,
              ),

              _row(
                'Email',
                customer.email,
              ),

              pw.SizedBox(height: 15),

              //////////////////////////////////////////////////
              // PAYMENT DETAILS
              //////////////////////////////////////////////////

              pw.Text(
                'Payment Details',
                style: pw.TextStyle(
                  fontWeight:
                      pw.FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              pw.SizedBox(height: 8),

              _row(
                'Amount Paid',
                payment.amount
                    .toStringAsFixed(2),
              ),

              _row(
                'Payment Method',
                payment.paymentMethod,
              ),

              _row(
                'Reference',
                payment.reference,
              ),

              _row(
                'Notes',
                payment.notes,
              ),

              pw.SizedBox(height: 15),

              //////////////////////////////////////////////////
              // ACCOUNT STATUS
              //////////////////////////////////////////////////

              pw.Text(
                'Account Status',
                style: pw.TextStyle(
                  fontWeight:
                      pw.FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              pw.SizedBox(height: 8),

              _row(
                'Total Credit',
                customer.totalCredit
                    .toStringAsFixed(2),
              ),

              _row(
                'Total Paid',
                customer.totalPaid
                    .toStringAsFixed(2),
              ),

              _row(
                'Outstanding Balance',
                customer
                    .outstandingBalance
                    .toStringAsFixed(2),
              ),

              pw.Spacer(),

              //////////////////////////////////////////////////
              // FOOTER
              //////////////////////////////////////////////////

              pw.Divider(),

              pw.Center(
                child: pw.Text(
                  'Thank you for your payment.',
                ),
              ),

              pw.SizedBox(height: 4),

              pw.Center(
                child: pw.Text(
                  'Generated by Gilbatech POS',
                  style: const pw.TextStyle(
                    color:
                        PdfColors.grey700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    final directory =
        await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}/receipt_${payment.id}.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file;
  }

  //////////////////////////////////////////////////
  // ROW
  //////////////////////////////////////////////////

  static pw.Widget _row(
    String label,
    String value,
  ) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.symmetric(
        vertical: 3,
      ),

      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 140,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),
          ),

          pw.Expanded(
            child: pw.Text(value),
          ),
        ],
      ),
    );
  }
}