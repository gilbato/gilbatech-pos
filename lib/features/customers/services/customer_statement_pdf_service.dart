import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/customer_model.dart';
import '../models/customer_statement_entry_model.dart';

class CustomerStatementPdfService {
  CustomerStatementPdfService._();

  //////////////////////////////////////////////////
  // GENERATE PDF
  //////////////////////////////////////////////////

  static Future<File> generateStatementPdf({
    required CustomerModel customer,
    required List<CustomerStatementEntryModel>
        entries,
    String companyName =
        'Gilbatech POS',
  }) async {
    final pdf = pw.Document();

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

            pw.SizedBox(height: 10),

            pw.Center(
              child: pw.Text(
                'Customer Statement',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight:
                      pw.FontWeight.bold,
                ),
              ),
            ),

            pw.Divider(),

            //////////////////////////////////////////////////
            // CUSTOMER INFO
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

            pw.Text(
              'Customer Code: ${customer.customerCode}',
            ),

            pw.Text(
              'Customer Name: ${customer.fullName}',
            ),

            pw.Text(
              'Phone: ${customer.phoneNumber}',
            ),

            pw.Text(
              'Email: ${customer.email}',
            ),

            pw.Text(
              'Address: ${customer.address}',
            ),

            pw.SizedBox(height: 20),

            //////////////////////////////////////////////////
            // ACCOUNT SUMMARY
            //////////////////////////////////////////////////

            pw.Text(
              'Account Summary',
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
                fontSize: 14,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Table(
              border:
                  pw.TableBorder.all(),

              children: [
                pw.TableRow(
                  children: [
                    _cell(
                      'Credit Limit',
                    ),
                    _cell(
                      customer.creditLimit
                          .toStringAsFixed(
                        2,
                      ),
                    ),
                  ],
                ),

                pw.TableRow(
                  children: [
                    _cell(
                      'Total Credit',
                    ),
                    _cell(
                      customer.totalCredit
                          .toStringAsFixed(
                        2,
                      ),
                    ),
                  ],
                ),

                pw.TableRow(
                  children: [
                    _cell(
                      'Total Paid',
                    ),
                    _cell(
                      customer.totalPaid
                          .toStringAsFixed(
                        2,
                      ),
                    ),
                  ],
                ),

                pw.TableRow(
                  children: [
                    _cell(
                      'Outstanding',
                    ),
                    _cell(
                      customer
                          .outstandingBalance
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
            // STATEMENT ENTRIES
            //////////////////////////////////////////////////

            pw.Text(
              'Statement Ledger',
              style: pw.TextStyle(
                fontWeight:
                    pw.FontWeight.bold,
                fontSize: 14,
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
                      'Description',
                    ),
                    _headerCell(
                      'Debit',
                    ),
                    _headerCell(
                      'Credit',
                    ),
                    _headerCell(
                      'Balance',
                    ),
                  ],
                ),

                ...entries.map(
                  (entry) =>
                      pw.TableRow(
                    children: [
                      _cell(
                        entry.createdAt
                            .toString()
                            .split(
                              ' ',
                            )
                            .first,
                      ),

                      _cell(
                        entry.description,
                      ),

                      _cell(
                        entry.debit
                            .toStringAsFixed(
                          2,
                        ),
                      ),

                      _cell(
                        entry.credit
                            .toStringAsFixed(
                          2,
                        ),
                      ),

                      _cell(
                        entry.balance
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

            pw.Text(
              'Generated on: ${DateTime.now()}',
            ),
          ];
        },
      ),
    );

    final directory =
        await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}/statement_${customer.customerCode}.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file;
  }

  //////////////////////////////////////////////////
  // CELL
  //////////////////////////////////////////////////

  static pw.Widget _cell(
    String text,
  ) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.all(
        6,
      ),
      child: pw.Text(text),
    );
  }

  //////////////////////////////////////////////////
  // HEADER CELL
  //////////////////////////////////////////////////

  static pw.Widget _headerCell(
    String text,
  ) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.all(
        6,
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight:
              pw.FontWeight.bold,
        ),
      ),
    );
  }
}