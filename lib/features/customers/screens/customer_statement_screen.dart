
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../shared/utils/currency_helper.dart';
import 'dart:io';
import 'package:pdf/pdf.dart';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';



import '../models/customer_model.dart';
import '../models/customer_statement_entry_model.dart';
import '../services/customer_statement_service.dart';
import '../../settings/services/settings_service.dart';

class CustomerStatementScreen extends StatefulWidget {
  final CustomerModel customer;

  const CustomerStatementScreen({
    super.key,
    required this.customer,
  });

  @override
  State<CustomerStatementScreen> createState() =>
      _CustomerStatementScreenState();
}

class _CustomerStatementScreenState
    extends State<CustomerStatementScreen> {
  List<CustomerStatementEntryModel>
      entries = [];

  bool isLoading = true;
  String currencySymbol = '';
  String creditLimitText = '';
  String totalCreditText = '';
  String totalPaidText = '';
  String outstandingText = '';
  String? lastGeneratedPdfPath;

  @override
  void initState() {
    super.initState();
    loadStatement();
    loadCurrencyValues();
  }
  Future<void> loadCurrencyValues() async {

  currencySymbol =
    await SettingsService.getValue(
      'currencySymbol',
    );

  final entries =
      await CustomerStatementService
          .getCustomerStatement(
    widget.customer.id,
  );

  double totalCredit = 0;
  double totalPaid = 0;
  double outstanding = 0;
  

  for (final entry in entries) {

    if (entry.type == 'OPENING') {
      totalCredit = entry.debit;
    }

    if (entry.type == 'PAYMENT') {
      totalPaid += entry.credit;
    }

    outstanding = entry.balance;
  }

  creditLimitText =
      await CurrencyHelper.money(
    widget.customer.creditLimit,
  );

  totalCreditText =
      await CurrencyHelper.money(
    totalCredit,
  );

  totalPaidText =
      await CurrencyHelper.money(
    totalPaid,
  );

  outstandingText =
      await CurrencyHelper.money(
    outstanding,
  );

  if (mounted) {
    setState(() {});
  }
}
  Future<void> loadStatement() async {
  setState(() {
    isLoading = true;
  });

  final data =
      await CustomerStatementService
          .getCustomerStatement(
    widget.customer.id,
  );

  await loadCurrencyValues();

  if (!mounted) return;

  setState(() {
    entries = data;
    isLoading = false;
  });
}

Future<void> exportPdf() async {

  final settings =
      await SettingsService
          .getBusinessSettings();

  final businessName =
      settings['shopName'] ?? '';

  final businessPhone =
      settings['phone'] ?? '';

  final businessEmail =
      settings['email'] ?? '';

  final businessAddress =
      settings['address'] ?? '';

  currencySymbol =
    await SettingsService.getValue(
      'currencySymbol',
    );

final startDate =
    entries.isNotEmpty
        ? entries.first.createdAt
        : DateTime.now();

final endDate =
    entries.isNotEmpty
        ? entries.last.createdAt
        : DateTime.now();

final pdf = pw.Document();


pdf.addPage(
  pw.MultiPage(

    footer: (context) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(
          fontSize: 10,
        ),
      ),
    ),

    build: (context) => [

      pw.Center(
        child: pw.Column(
          children: [

            pw.Text(
              businessName,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),

              pw.Text(
                businessAddress,
              ),

              pw.Text(
                businessPhone,
              ),

              pw.Text(
                businessEmail,
              ),

              pw.SizedBox(height: 10),

              pw.Text(
                'CUSTOMER STATEMENT',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight:
                      pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 5),

pw.Text(
  'Statement Period: '
  '${DateFormat('dd/MM/yyyy').format(startDate)}'
  ' - '
  '${DateFormat('dd/MM/yyyy').format(endDate)}',
),

pw.Text(
  'Generated: '
  '${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
),



              pw.Divider(),
            ],
          ),
        ),
pw.SizedBox(height: 10),

pw.Row(
  mainAxisAlignment:
      pw.MainAxisAlignment.spaceBetween,
  children: [

   pw.Column(
  crossAxisAlignment:
      pw.CrossAxisAlignment.start,
  children: [

    pw.Text(
      'Customer: ${widget.customer.fullName}',
    ),

    pw.Text(
      'Phone: ${widget.customer.phoneNumber}',
    ),

    if (widget.customer.email.isNotEmpty)
      pw.Text(
        'Email: ${widget.customer.email}',
      ),

    pw.Text(
      'Code: ${widget.customer.customerCode}',
    ),

    if (widget.customer.address.isNotEmpty)
      pw.Text(
        'Address: ${widget.customer.address}',
      ),
      pw.Text(
  'Credit Limit: $creditLimitText',
),
  ],
),
      
    pw.Column(
      crossAxisAlignment:
          pw.CrossAxisAlignment.end,
      children: [

        pw.Text(
          'Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
        ),

        pw.Text(
          'Statement No: STM-${widget.customer.id.substring(0, 8)}',
        ),
      ],
    ),
  ],
),

pw.SizedBox(height: 15),

        pw.SizedBox(height: 20),

        

       pw.Table(
  border: pw.TableBorder.all(),

  columnWidths: {
    0: const pw.FixedColumnWidth(90),
    1: const pw.FlexColumnWidth(),
    2: const pw.FixedColumnWidth(120),
    3: const pw.FixedColumnWidth(120),
  },

  children: [

    pw.TableRow(
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey300,
      ),
      children: [

        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(
            'Date',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),

        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(
            'Description',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),

        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(
            'Amount',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),

        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(
            'Balance',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    ),

    ...entries.asMap().entries.map(
  (item) {

    final index = item.key;
    final entry = item.value;

    return pw.TableRow(
      decoration: pw.BoxDecoration(
        color: index.isEven
            ? PdfColors.white
            : PdfColors.grey100,
      ),
      children: [

        pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(
            DateFormat(
              'dd/MM/yyyy',
            ).format(
              entry.createdAt,
            ),
          ),
        ),
        

          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Text(
              entry.description,
            ),
          ),

          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                entry.type == 'PAYMENT'
                    ? '-${NumberFormat.currency(
                          symbol: '$currencySymbol ',
                          decimalDigits: 2,
                        ).format(entry.credit)}'
                    : '+${NumberFormat.currency(
                          symbol: '$currencySymbol ',
                          decimalDigits: 2,
                        ).format(entry.debit)}',
              ),
            ),
          ),

         pw.Padding(
  padding: const pw.EdgeInsets.all(5),
  child: pw.Align(
    alignment: pw.Alignment.centerRight,
    child: pw.Text(
      NumberFormat.currency(
        symbol: '$currencySymbol ',
        decimalDigits: 2,
      ).format(
        entry.balance,
      ),
    ),
  ),
),

        ],
      );
    },
  ),

],
),
pw.SizedBox(height: 15),

pw.SizedBox(height: 15),

pw.Container(
  padding: const pw.EdgeInsets.all(10),
  decoration: pw.BoxDecoration(
    border: pw.Border.all(),
  ),
  child: pw.Column(
    children: [

      pw.Row(
        mainAxisAlignment:
            pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Total Credit'),
          pw.Text(totalCreditText),
        ],
      ),

      pw.SizedBox(height: 5),

      pw.Row(
        mainAxisAlignment:
            pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Total Paid'),
          pw.Text(totalPaidText),
        ],
      ),

      pw.SizedBox(height: 5),

      pw.Row(
        mainAxisAlignment:
            pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Outstanding Balance',
            style: pw.TextStyle(
              fontWeight:
                  pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            outstandingText,
            style: pw.TextStyle(
              fontWeight:
                  pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    ],
  ),
),
pw.SizedBox(height: 30),

pw.Divider(),

pw.Center(
  child: pw.Text(
    'Generated by Gilbatech POS',
    style: const pw.TextStyle(
      fontSize: 10,
    ),
  ),
),

pw.Center(
  child: pw.Text(
    DateFormat(
      'dd/MM/yyyy HH:mm',
    ).format(DateTime.now()),
    style: const pw.TextStyle(
      fontSize: 10,
    ),
  ),
),
      ],
    ),
  );

  final dir =
      await getApplicationDocumentsDirectory();

  final file = File(
  '${dir.path}/Statement_'
  '${widget.customer.customerCode}_'
  '${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
);

lastGeneratedPdfPath = file.path;

await file.writeAsBytes(
  await pdf.save(),
);

  await file.writeAsBytes(
    await pdf.save(),
  );
  final result =
    await OpenFilex.open(
  file.path,
);

debugPrint(
  'OPEN FILE RESULT: ${result.message}',
);

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'PDF saved to ${file.path}',
      ),
    ),
  );
}

Future<void> sharePdf() async {

  try {

    if (lastGeneratedPdfPath == null) {
      await exportPdf();
    }

    if (lastGeneratedPdfPath == null) {
      return;
    }

    final file = File(
      lastGeneratedPdfPath!,
    );

    if (!await file.exists()) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PDF file not found',
          ),
        ),
      );

      return;
    }

    await Share.shareXFiles(
      [
        XFile(file.path),
      ],
      text: 'Customer Statement',
    );

  } catch (e) {

    debugPrint(
      'SHARE ERROR: $e',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Share Error: $e',
        ),
      ),
    );
  }
}

Future<void> printStatement() async {
  try {
await loadCurrencyValues();
    debugPrint('PRINT BUTTON CLICKED');

    final settings =
    await SettingsService
        .getBusinessSettings();

currencySymbol =
    await SettingsService.getValue(
      'currencySymbol',
    );

final shopName =
    settings['shopName'] ?? '';

final address =
    settings['address'] ?? '';

final phone =
    settings['phone'] ?? '';

final email =
    settings['email'] ?? '';

final website =
    settings['website'] ?? '';

final slogan =
    settings['companySlogan'] ?? '';

final logoPath =
    settings['logoPath'] ?? '';

 pw.MemoryImage? logo;

if (logoPath.isNotEmpty) {
  final logoFile = File(
    logoPath,
  );

  if (await logoFile.exists()) {
    logo = pw.MemoryImage(
      await logoFile.readAsBytes(),
    );
  }
}   
final startDate =
    entries.isNotEmpty
        ? entries.first.createdAt
        : DateTime.now();

final endDate =
    entries.isNotEmpty
        ? entries.last.createdAt
        : DateTime.now();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Row(
  crossAxisAlignment:
      pw.CrossAxisAlignment.start,
  children: [

    if (logo != null)
      pw.Container(
        width: 110,
        height: 110,
        child: pw.Image(logo),
      ),

    pw.SizedBox(width: 15),

    pw.Expanded(
      child: pw.Column(
        crossAxisAlignment:
            pw.CrossAxisAlignment.start,
        children: [

          pw.Text(
            shopName,
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight:
                  pw.FontWeight.bold,
            ),
          ),

          if (slogan.isNotEmpty)
            pw.Text(slogan),

          if (address.isNotEmpty)
            pw.Text(address),

          if (phone.isNotEmpty)
            pw.Text(phone),

          if (email.isNotEmpty)
            pw.Text(email),

          if (website.isNotEmpty)
            pw.Text(website),

          pw.SizedBox(height: 10),

          pw.Text(
            'CUSTOMER STATEMENT',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight:
                  pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),

pw.Text(
  'Statement Period: '
  '${DateFormat('dd/MM/yyyy').format(startDate)}'
  ' - '
  '${DateFormat('dd/MM/yyyy').format(endDate)}',
),

pw.Text(
  'Generated: '
  '${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
),



          pw.Divider(),
        ],
      ),
    ),
  ],
),

pw.SizedBox(height: 10),

pw.Container(
  padding: const pw.EdgeInsets.all(8),
  decoration: pw.BoxDecoration(
    border: pw.Border.all(),
  ),
  child: pw.Column(
    crossAxisAlignment:
        pw.CrossAxisAlignment.start,
    children: [

      pw.Text(
        'Customer: ${widget.customer.fullName}',
      ),

      pw.Text(
        'Customer Code: ${widget.customer.customerCode}',
      ),

      pw.Text(
        'Phone: ${widget.customer.phoneNumber}',
      ),

      if (widget.customer.email.isNotEmpty)
        pw.Text(
          'Email: ${widget.customer.email}',
        ),

      if (widget.customer.address.isNotEmpty)
        pw.Text(
          'Address: ${widget.customer.address}',
        ),

      pw.Text(
        'Credit Limit: $creditLimitText',
      ),
    ],
  ),
),

pw.SizedBox(height: 15),

          pw.SizedBox(height: 20),

          pw.Table(
  border: pw.TableBorder.all(),
 
  columnWidths: {
  0: const pw.FixedColumnWidth(75),
  1: const pw.FlexColumnWidth(),
  2: const pw.FixedColumnWidth(130),
  3: const pw.FixedColumnWidth(130),
},

  children: [

    //////////////////////////////////////////////////
// HEADER
//////////////////////////////////////////////////

pw.TableRow(
  decoration: const pw.BoxDecoration(
    color: PdfColors.grey300,
  ),
  children: [

    pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        'Date',
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),

    pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        'Description',
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),

    pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        'Amount',
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),

    pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        'Balance',
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    ),
  ],
),

   //////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

...entries.map(
  (entry) => pw.TableRow(
    children: [

      //////////////////////////////////////////////////
      // DATE
      //////////////////////////////////////////////////

      pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          DateFormat(
            'dd/MM/yyyy',
          ).format(
            entry.createdAt,
          ),
        ),
      ),

      //////////////////////////////////////////////////
      // DESCRIPTION
      //////////////////////////////////////////////////

      pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          entry.description,
        ),
      ),

      //////////////////////////////////////////////////
      // AMOUNT
      //////////////////////////////////////////////////

    pw.Padding(
  padding: const pw.EdgeInsets.all(5),
  child: pw.Container(
    alignment: pw.Alignment.centerRight,
    child: pw.Text(
      entry.type == 'PAYMENT'
          ? '-${NumberFormat.currency(
                symbol: '$currencySymbol ',
                decimalDigits: 2,
              ).format(entry.credit)}'
          : '+${NumberFormat.currency(
                symbol: '$currencySymbol ',
                decimalDigits: 2,
              ).format(entry.debit)}',
      textAlign: pw.TextAlign.right,
      maxLines: 1,
    ),
  ),
),
 //////////////////////////////////////////////////
// BALANCE
//////////////////////////////////////////////////

pw.Padding(
  padding: const pw.EdgeInsets.all(5),
  child: pw.Container(
    alignment: pw.Alignment.centerRight,
    child: pw.Text(
      NumberFormat.currency(
        symbol: '$currencySymbol ',
        decimalDigits: 2,
      ).format(entry.balance),
      textAlign: pw.TextAlign.right,
      maxLines: 1,
    ),
  ),
),
],
),
),
],
),


pw.SizedBox(height: 15),

pw.Divider(),

pw.Row(
  mainAxisAlignment:
      pw.MainAxisAlignment.spaceBetween,
  children: [

    pw.Text(
      'Total Credit:',
    ),

    pw.Text(
      totalCreditText,
    ),
  ],
),

pw.Row(
  mainAxisAlignment:
      pw.MainAxisAlignment.spaceBetween,
  children: [

    pw.Text(
      'Total Paid:',
    ),

    pw.Text(
      totalPaidText,
    ),
  ],
),

pw.Row(
  mainAxisAlignment:
      pw.MainAxisAlignment.spaceBetween,
  children: [

    pw.Text(
      'Credit Limit:',
    ),

    pw.Text(
      creditLimitText,
    ),
  ],
),

pw.SizedBox(height: 10),

pw.Container(
  padding: const pw.EdgeInsets.all(10),
  alignment: pw.Alignment.centerRight,
  decoration: pw.BoxDecoration(
    border: pw.Border.all(),
  ),
  child: pw.Text(
    'Outstanding Balance: $outstandingText',
    style: pw.TextStyle(
      fontSize: 16,
      fontWeight: pw.FontWeight.bold,
    ),
  ),
),

pw.SizedBox(height: 20),

pw.Divider(),

pw.Center(
  child: pw.Text(
    'Generated by Gilbatech POS',
    style: const pw.TextStyle(
      fontSize: 10,
    ),
  ),
),

pw.Center(
  child: pw.Text(
    DateFormat(
      'dd/MM/yyyy HH:mm',
    ).format(
      DateTime.now(),
    ),
  ),
),

],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
    );

    debugPrint('PRINT DIALOG OPENED');
  } catch (e) {
    debugPrint('PRINT ERROR: $e');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Print Error: $e',
        ),
      ),
    );
  }
}

  Widget buildSummaryCard({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
}) {
  return Container(
    padding: const EdgeInsets.all(16),

    decoration: BoxDecoration(
      color: color.withValues(
        alpha: 0.08,
      ),
      borderRadius: BorderRadius.circular(
        16,
      ),
      border: Border.all(
        color: color.withValues(
          alpha: 0.15,
        ),
      ),
    ),

    child: Column(
      mainAxisAlignment:
          MainAxisAlignment.center,

      children: [

        Icon(
          icon,
          color: color,
          size: 30,
        ),

        const SizedBox(
          height: 10,
        ),

        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            textAlign:
                TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(
          height: 6,
        ),

        Text(
          title,
          textAlign:
              TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(
    BuildContext context,
  ) {
    final customer =
        widget.customer;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Customer Statement',
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () async {
  await loadStatement();
  await loadCurrencyValues();
},

        child: ListView(
          padding:
              const EdgeInsets.all(
            16,
          ),

          children: [
            //////////////////////////////////////////////////
            // CUSTOMER HEADER
            //////////////////////////////////////////////////

            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(
                  20,
                ),

                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      child: Text(
                        customer
                            .fullName[0]
                            .toUpperCase(),
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    Text(
                      customer
                          .fullName,
                      style:
                          const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      customer
                          .customerCode,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // SUMMARY
            //////////////////////////////////////////////////

            GridView.count(
              shrinkWrap: true,

              physics:
                  const NeverScrollableScrollPhysics(),

              crossAxisCount: 2,

              crossAxisSpacing: 12,

              mainAxisSpacing: 12,

              childAspectRatio:
                  1.2,

              children: [
                buildSummaryCard(
                  title:
                      'Credit Limit',
                  value: creditLimitText, 
                       
                  icon:
                      Icons.credit_score,
                  color:
                      Colors.blue,
                ),

                buildSummaryCard(
                  title:
                      'Total Credit',
                  value: totalCreditText,
                  icon: Icons
                      .account_balance_wallet,
                  color:
                      Colors.orange,
                ),

                buildSummaryCard(
                  title:
                      'Total Paid',
                  value: totalPaidText,
                  icon:
                      Icons.payments,
                  color:
                      Colors.green,
                ),

                buildSummaryCard(
                  title:
                      'Outstanding',
                  value: outstandingText,
                  icon:
                      Icons.warning,
                  color:
                      Colors.red,
                ),
              ],
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // LEDGER
            //////////////////////////////////////////////////

            const Text(
              'Statement Ledger',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            if (isLoading)
              const Center(
                child:
                    CircularProgressIndicator(),
              )
            else if (entries.isEmpty)
              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    24,
                  ),
                  child: Center(
                    child: Text(
                      'No statement entries found',
                    ),
                  ),
                ),
              )
            else
              ...entries.map(
                (
                  entry,
                ) {
                  final isPayment =
    entry.type ==
        'PAYMENT';

final amountText =
    NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    ).format(
      isPayment
          ? entry.credit
          : entry.debit,
    );

final balanceText =
    NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    ).format(
      entry.balance,
    );


                  return Card(
                    margin:
                        const EdgeInsets.only(
                      bottom: 10,
                    ),

                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            isPayment
                                ? Colors
                                    .green
                                : Colors
                                    .orange,

                        child: Icon(
                          isPayment
                              ? Icons
                                  .payments
                              : Icons
                                  .receipt_long,
                          color: Colors
                              .white,
                        ),
                      ),

                      title: Text(
                        entry
                            .description,
                      ),

                      subtitle: Column(
  crossAxisAlignment:
      CrossAxisAlignment.start,
  children: [

    if (entry.reference.isNotEmpty)
      Text(
        entry.reference.length > 12
            ? 'Receipt #${entry.reference.substring(0, 8)}'
            : entry.reference,
      ),

    Text(
      DateFormat(
        'dd MMM yyyy',
      ).format(
        entry.createdAt,
      ),
    ),

    if (entry.notes.isNotEmpty) ...[
      const SizedBox(height: 4),

      Container(
        margin: const EdgeInsets.only(
          top: 4,
        ),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius:
              BorderRadius.circular(8),
        ),
        child: Text(
          entry.notes,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    ],
  ],
),
                      trailing:
                          Column(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        crossAxisAlignment:
                            CrossAxisAlignment
                                .end,

                        children: [
                          Text(
  isPayment
      ? '-$amountText'
      : '+$amountText',
  style: TextStyle(
    color: isPayment
        ? Colors.green
        : Colors.orange,
    fontWeight:
        FontWeight.bold,
  ),
),

Text(
  'Bal: $balanceText',
),
                        ],
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // ACTIONS
            //////////////////////////////////////////////////

  ElevatedButton.icon(
  onPressed: exportPdf,
  icon: const Icon(Icons.picture_as_pdf),
  label: const Text('Export PDF'),
),

const SizedBox(height: 10),

ElevatedButton.icon(
  onPressed: sharePdf,
  icon: const Icon(Icons.share),
  label: const Text('Share PDF'),
),
            const SizedBox(height: 10),

ElevatedButton.icon(
  onPressed: printStatement,
  icon: const Icon(Icons.print),
  label: const Text('Print Statement'),
),

const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

