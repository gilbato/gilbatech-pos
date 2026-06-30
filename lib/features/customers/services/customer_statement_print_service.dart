import 'dart:io';
import 'package:printing/printing.dart';

class CustomerStatementPrintService {
  CustomerStatementPrintService._();

  static Future<void> printPdf(
    File file,
  ) async {
    final bytes =
        await file.readAsBytes();

    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
    );
  }
}