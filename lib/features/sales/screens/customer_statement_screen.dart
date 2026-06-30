
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../models/customer_credit_summary_model.dart';
import '../services/credit_customer_service.dart';
import '../services/pdf_credit_statement_service.dart';

class CustomerStatementScreen
    extends StatefulWidget {

  const CustomerStatementScreen({
    super.key,
  });

  @override
  State<CustomerStatementScreen>
      createState() =>
          _CustomerStatementScreenState();
}

class _CustomerStatementScreenState
    extends State<
        CustomerStatementScreen> {

  //////////////////////////////////////////////////
  // SERVICES
  //////////////////////////////////////////////////

  final CreditCustomerService
      _customerService =
      CreditCustomerService();

  final PdfCreditStatementService
      _pdfService =
      PdfCreditStatementService();

  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      phoneController =
      TextEditingController();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = false;

  CustomerCreditSummaryModel?
      summary;

  File? pdfFile;

  //////////////////////////////////////////////////
  // SEARCH CUSTOMER
  //////////////////////////////////////////////////

  Future<void>
      searchCustomer() async {

    final phone =
        phoneController.text.trim();

    if (phone.isEmpty) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final result =
          await _customerService
              .getSummary(
        phone,
      );

      if (!mounted) {
        return;
      }

      setState(() {

        summary = result;

        pdfFile = null;
      });

    } finally {

      if (mounted) {

        setState(() {
          loading = false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // GENERATE PDF
  //////////////////////////////////////////////////

  Future<void>
      generatePdf() async {

    if (summary == null) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final file =
          await _pdfService
              .generate(
        summary: summary!,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        pdfFile = file;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Statement generated',
          ),
        ),
      );

    } finally {

      if (mounted) {

        setState(() {
          loading = false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // OPEN PDF
  //////////////////////////////////////////////////

  Future<void>
      openPdf() async {

    if (pdfFile == null) {
      return;
    }

    await OpenFilex.open(
      pdfFile!.path,
    );
  }

  //////////////////////////////////////////////////
  // SHARE PDF
  //////////////////////////////////////////////////

  Future<void>
      sharePdf() async {

    if (pdfFile == null) {
      return;
    }

    await Share.shareXFiles(
      [
        XFile(
          pdfFile!.path,
        ),
      ],
    );
  }

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Customer Statement',
        ),
      ),

      body: SingleChildScrollView(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(

          children: [

            //////////////////////////////////////////////////
            // SEARCH
            //////////////////////////////////////////////////

            TextField(

              controller:
                  phoneController,

              decoration:
                  InputDecoration(

                labelText:
                    'Customer Phone',

                suffixIcon:
                    IconButton(

                  icon: const Icon(
                    Icons.search,
                  ),

                  onPressed:
                      searchCustomer,
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // LOADING
            //////////////////////////////////////////////////

            if (loading)

              const CircularProgressIndicator(),

            //////////////////////////////////////////////////
            // CUSTOMER INFO
            //////////////////////////////////////////////////

            if (summary != null)

              Card(

                child: Padding(

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      Text(
                        summary!
                            .customerName,
                        style:
                            const TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Text(
                        summary!
                            .customerPhone,
                      ),

                      Text(
                        'Outstanding: '
                        '${summary!.outstandingBalance.toStringAsFixed(2)}',
                      ),

                      Text(
                        'Active Loans: '
                        '${summary!.activeLoans}',
                      ),

                      Text(
                        'Overdue Loans: '
                        '${summary!.overdueLoans}',
                      ),

                      Text(
                        'Risk Level: '
                        '${summary!.riskLevel}',
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // PDF ACTIONS
            //////////////////////////////////////////////////

            if (summary != null)

              SizedBox(

                width:
                    double.infinity,

                child:
                    ElevatedButton.icon(

                  onPressed:
                      generatePdf,

                  icon:
                      const Icon(
                    Icons.picture_as_pdf,
                  ),

                  label:
                      const Text(
                    'Generate Statement',
                  ),
                ),
              ),

            const SizedBox(
              height: 10,
            ),

            if (pdfFile != null)

              SizedBox(

                width:
                    double.infinity,

                child:
                    ElevatedButton.icon(

                  onPressed:
                      openPdf,

                  icon:
                      const Icon(
                    Icons.open_in_new,
                  ),

                  label:
                      const Text(
                    'Open PDF',
                  ),
                ),
              ),

            const SizedBox(
              height: 10,
            ),

            if (pdfFile != null)

              SizedBox(

                width:
                    double.infinity,

                child:
                    ElevatedButton.icon(

                  onPressed:
                      sharePdf,

                  icon:
                      const Icon(
                    Icons.share,
                  ),

                  label:
                      const Text(
                    'Share PDF',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

