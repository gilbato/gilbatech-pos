
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../shared/utils/currency_helper.dart';
import '../../settings/services/settings_service.dart';

class ReportExporter {
  ReportExporter._();

  //////////////////////////////////////////////////
// FORMAT VALUE
//////////////////////////////////////////////////

static Future<String> _formatValue(
  dynamic value,
) async {

  if (value is double) {
    return CurrencyHelper.money(
      value,
    );
  }

  if (value is int) {
    return value.toString();
  }

  return value.toString();
}
  //////////////////////////////////////////////////
  // EXPORT PDF
  //////////////////////////////////////////////////

  static Future<File> exportPdf({
    required String title,
    required List<List<dynamic>> rows,
  }) async {
    final shopName =
        await SettingsService.getValue(
      'shopName',
    );

    final ownerName =
        await SettingsService.getValue(
      'ownerName',
    );

    final address =
        await SettingsService.getValue(
      'address',
    );

    final phone =
        await SettingsService.getValue(
      'phone',
    );

    final email =
        await SettingsService.getValue(
      'email',
    );

    final tableData =
        <List<String>>[];

    for (final row in rows) {
      final formattedRow =
          <String>[];

      for (final cell in row) {
        formattedRow.add(
          await _formatValue(
            cell,
          ),
        );
      }

      tableData.add(
        formattedRow,
      );
    }

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat:
            PdfPageFormat.a4,
        margin:
            const pw.EdgeInsets.all(
          24,
        ),
        build: (
          context,
        ) {
          return [
            //////////////////////////////////////////////////
            // HEADER
            //////////////////////////////////////////////////

            pw.Container(
              padding:
                  const pw.EdgeInsets.all(
                12,
              ),
              decoration:
                  pw.BoxDecoration(
                border:
                    pw.Border.all(
                  color:
                      PdfColors.blue900,
                ),
              ),
              child: pw.Column(
                crossAxisAlignment:
                    pw.CrossAxisAlignment
                        .start,
                children: [
                  pw.Text(
                    shopName.isEmpty
                        ? 'GILBATECH POS'
                        : shopName,
                    style:
                        pw.TextStyle(
                      fontSize: 22,
                      fontWeight:
                          pw.FontWeight
                              .bold,
                    ),
                  ),

                  if (ownerName
                      .isNotEmpty)
                    pw.Text(
                      'Owner: $ownerName',
                    ),

                  if (address
                      .isNotEmpty)
                    pw.Text(
                      address,
                    ),

                  if (phone
                      .isNotEmpty)
                    pw.Text(
                      'Phone: $phone',
                    ),

                  if (email
                      .isNotEmpty)
                    pw.Text(
                      'Email: $email',
                    ),
                ],
              ),
            ),

            pw.SizedBox(
              height: 20,
            ),

            pw.Center(
              child: pw.Text(
                title,
                style:
                    pw.TextStyle(
                  fontSize: 18,
                  fontWeight:
                      pw.FontWeight
                          .bold,
                ),
              ),
            ),

            pw.SizedBox(
              height: 10,
            ),

            pw.Center(
              child: pw.Text(
                'Generated: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}',
              ),
            ),

            pw.SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // TABLE
            //////////////////////////////////////////////////

            pw.TableHelper
                .fromTextArray(
              border:
                  pw.TableBorder.all(),
              headerDecoration:
                  const pw.BoxDecoration(
                color:
                    PdfColors.blue900,
              ),
              headerStyle:
                  pw.TextStyle(
                color:
                    PdfColors.white,
                fontWeight:
                    pw.FontWeight
                        .bold,
              ),
              data: tableData,
            ),

            pw.SizedBox(
              height: 20,
            ),

            pw.Divider(),

            pw.SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // SIGNATURES
            //////////////////////////////////////////////////

            pw.Row(
              mainAxisAlignment:
                  pw.MainAxisAlignment
                      .spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Container(
                      width: 150,
                      child:
                          pw.Divider(),
                    ),
                    pw.Text(
                      'Manager Signature',
                    ),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Container(
                      width: 150,
                      child:
                          pw.Divider(),
                    ),
                    pw.Text(
                      'Owner Signature',
                    ),
                  ],
                ),
              ],
            ),

            pw.SizedBox(
              height: 20,
            ),

            pw.Divider(),

            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    shopName.isEmpty
                        ? 'Business Report'
                        : shopName,
                  ),
                  pw.Text(
                    'Powered by Gilbatech POS Enterprise',
                  ),
                  pw.Text(
                    'Confidential Business Report',
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    final dir =
        await getApplicationDocumentsDirectory();

    final file = File(
      '${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file;
  }

  //////////////////////////////////////////////////
  // EXPORT EXCEL
  //////////////////////////////////////////////////

  static Future<File> exportExcel({
    required String sheetName,
    required List<List<dynamic>> rows,
  }) async {
    final excel =
        Excel.createExcel();

    final sheet =
        excel[sheetName];

    for (final row in rows) {
      sheet.appendRow(
        row
            .map(
              (value) =>
                  TextCellValue(
                value.toString(),
              ),
            )
            .toList(),
      );
    }

    final bytes =
        excel.encode();

    if (bytes == null) {
      throw Exception(
        'Failed to generate Excel file.',
      );
    }

    final dir =
        await getApplicationDocumentsDirectory();

    final file = File(
      '${dir.path}/executive_report_${DateTime.now().millisecondsSinceEpoch}.xlsx',
    );

    await file.writeAsBytes(
      bytes,
    );

    return file;
  }

  //////////////////////////////////////////////////
  // OPEN FILE
  //////////////////////////////////////////////////

  static Future<void> openFile(
    File file,
  ) async {
    final result =
        await OpenFilex.open(
      file.path,
    );

    if (result.type !=
        ResultType.done) {
      throw Exception(
        result.message,
      );
    }
  }

  //////////////////////////////////////////////////
  // EXPORT PDF + OPEN
  //////////////////////////////////////////////////

  static Future<File>
      exportPdfAndOpen({
    required String title,
    required List<List<dynamic>> rows,
  }) async {
    final file =
        await exportPdf(
      title: title,
      rows: rows,
    );

    await openFile(
      file,
    );

    return file;
  }

  //////////////////////////////////////////////////
  // EXPORT EXCEL + OPEN
  //////////////////////////////////////////////////

  static Future<File>
      exportExcelAndOpen({
    required String sheetName,
    required List<List<dynamic>> rows,
  }) async {
    final file =
        await exportExcel(
      sheetName:
          sheetName,
      rows: rows,
    );

    await openFile(
      file,
    );

    return file;
  }
}

