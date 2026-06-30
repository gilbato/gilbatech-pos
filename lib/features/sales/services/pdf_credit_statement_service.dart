import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/customer_credit_summary_model.dart';

class PdfCreditStatementService {

  //////////////////////////////////////////////////
  // GENERATE PDF
  //////////////////////////////////////////////////

  Future<File> generate({

    required CustomerCreditSummaryModel
        summary,

  }) async {

    final pdf =
        pw.Document();

    pdf.addPage(

      pw.Page(

        pageFormat:
            PdfPageFormat.a4,

        build: (context) {

          return pw.Column(

            crossAxisAlignment:
                pw.CrossAxisAlignment
                    .start,

            children: [

              //////////////////////////////////////////////////
              // TITLE
              //////////////////////////////////////////////////

              pw.Text(

                'CUSTOMER CREDIT STATEMENT',

                style:
                    pw.TextStyle(
                  fontSize: 22,
                  fontWeight:
                      pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(
                height: 20,
              ),

              //////////////////////////////////////////////////
              // CUSTOMER
              //////////////////////////////////////////////////

              pw.Text(
                'Customer: '
                '${summary.customerName}',
              ),

              pw.Text(
                'Phone: '
                '${summary.customerPhone}',
              ),

              pw.SizedBox(
                height: 20,
              ),

              //////////////////////////////////////////////////
              // CREDIT
              //////////////////////////////////////////////////

              pw.Text(
                'Outstanding Balance: '
                '${summary.outstandingBalance.toStringAsFixed(2)}',
              ),

              pw.Text(
                'Active Loans: '
                '${summary.activeLoans}',
              ),

              pw.Text(
                'Overdue Loans: '
                '${summary.overdueLoans}',
              ),

              pw.Text(
                'Risk Level: '
                '${summary.riskLevel}',
              ),

              pw.SizedBox(
                height: 20,
              ),

              //////////////////////////////////////////////////
              // DATE
              //////////////////////////////////////////////////

              pw.Text(
                'Generated: '
                '${DateTime.now()}',
              ),
            ],
          );
        },
      ),
    );

    final directory =
        await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}/credit_statement_${summary.customerPhone}.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file;
  }
}