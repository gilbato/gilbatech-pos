import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/customer_payment_model.dart';

class CustomerCollectionPdfService {
  CustomerCollectionPdfService._();

  //////////////////////////////////////////////////
  // GENERATE COLLECTION REPORT
  //////////////////////////////////////////////////

  static Future<File> generateReport({
    required List<CustomerPaymentModel>
        payments,

    String reportTitle =
        'Customer Collection Report',

    String companyName =
        'Gilbatech POS',
  }) async {
    final pdf = pw.Document();

    double totalCollected = 0;

    for (final payment
        in payments) {
      totalCollected +=
          payment.amount;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,

        build: (context) {
          return [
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

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                reportTitle,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight:
                      pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                'Generated: ${DateTime.now()}',
              ),
            ),

            pw.Divider(),

            //////////////////////////////////////////////////
            // SUMMARY
            //////////////////////////////////////////////////

            pw.Text(
              'Collection Summary',
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
                fontSize: 16,
              ),
            ),

            pw.SizedBox(height: 10),

            pw.Table(
              border:
                  pw.TableBorder.all(),

              children: [
                pw.TableRow(
                  children: [
                    _cell(
                      'Total Transactions',
                    ),
                    _cell(
                      payments.length
                          .toString(),
                    ),
                  ],
                ),

                pw.TableRow(
                  children: [
                    _cell(
                      'Total Collected',
                    ),
                    _cell(
                      totalCollected
                          .toStringAsFixed(
                        2,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 20),

            //////////////////////////////////////////////////
            // COLLECTION DETAILS
            //////////////////////////////////////////////////

            pw.Text(
              'Collection Details',
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
                fontSize: 16,
              ),
            ),

            pw.SizedBox(height: 10),

            pw.Table(
              border:
                  pw.TableBorder.all(),

              columnWidths: {
                0: const pw.FlexColumnWidth(
                  2,
                ),
                1: const pw.FlexColumnWidth(
                  3,
                ),
                2: const pw.FlexColumnWidth(
                  2,
                ),
                3: const pw.FlexColumnWidth(
                  2,
                ),
                4: const pw.FlexColumnWidth(
                  2,
                ),
              },

              children: [
                //////////////////////////////////////////////////
                // HEADER ROW
                //////////////////////////////////////////////////

                pw.TableRow(
                  decoration:
                      const pw.BoxDecoration(
                    color:
                        PdfColors.grey300,
                  ),

                  children: [
                    _headerCell(
                      'Date',
                    ),

                    _headerCell(
                      'Customer',
                    ),

                    _headerCell(
                      'Method',
                    ),

                    _headerCell(
                      'Reference',
                    ),

                    _headerCell(
                      'Amount',
                    ),
                  ],
                ),

                //////////////////////////////////////////////////
                // DATA ROWS
                //////////////////////////////////////////////////

                ...payments.map(
                  (payment) =>
                      pw.TableRow(
                    children: [
                      _cell(
                        payment
                            .paymentDate
                            .toString()
                            .split(
                              ' ',
                            )
                            .first,
                      ),

                      _cell(
                        payment
                            .customerName,
                      ),

                      _cell(
                        payment
                            .paymentMethod,
                      ),

                      _cell(
                        payment.reference,
                      ),

                      _cell(
                        payment.amount
                            .toStringAsFixed(
                          2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 20),

            //////////////////////////////////////////////////
            // FOOTER
            //////////////////////////////////////////////////

            pw.Divider(),

            pw.Text(
              'End of Report',
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),
          ];
        },
      ),
    );

    final directory =
        await getApplicationDocumentsDirectory();

    final timestamp =
        DateTime.now()
            .millisecondsSinceEpoch;

    final file = File(
      '${directory.path}/collection_report_$timestamp.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file;
  }

  //////////////////////////////////////////////////
  // DAILY REPORT
  //////////////////////////////////////////////////

  static Future<File>
      generateDailyReport({
    required List<CustomerPaymentModel>
        payments,
  }) {
    return generateReport(
      payments: payments,
      reportTitle:
          'Daily Collection Report',
    );
  }

  //////////////////////////////////////////////////
  // WEEKLY REPORT
  //////////////////////////////////////////////////

  static Future<File>
      generateWeeklyReport({
    required List<CustomerPaymentModel>
        payments,
  }) {
    return generateReport(
      payments: payments,
      reportTitle:
          'Weekly Collection Report',
    );
  }

  //////////////////////////////////////////////////
  // MONTHLY REPORT
  //////////////////////////////////////////////////

  static Future<File>
      generateMonthlyReport({
    required List<CustomerPaymentModel>
        payments,
  }) {
    return generateReport(
      payments: payments,
      reportTitle:
          'Monthly Collection Report',
    );
  }

  //////////////////////////////////////////////////
  // CELL
  //////////////////////////////////////////////////

  static pw.Widget _cell(
    String value,
  ) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.all(
        6,
      ),
      child: pw.Text(
        value,
      ),
    );
  }

  //////////////////////////////////////////////////
  // HEADER CELL
  //////////////////////////////////////////////////

  static pw.Widget _headerCell(
    String value,
  ) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.all(
        6,
      ),
      child: pw.Text(
        value,
        style: pw.TextStyle(
          fontWeight:
              pw.FontWeight.bold,
        ),
      ),
    );
  }
}