
import 'package:flutter/material.dart';

import '../models/receipt_model.dart';

import '../widgets/receipt_actions.dart';
import '../widgets/receipt_customer_card.dart';
import '../widgets/receipt_footer.dart';
import '../widgets/receipt_header.dart';
import '../widgets/receipt_info_card.dart';
import '../widgets/receipt_items_table.dart';
import '../widgets/receipt_payment_card.dart';
import '../widgets/receipt_total_card.dart';

class ReceiptDialog extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptDialog({
    super.key,
    required this.receipt,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final size =
        MediaQuery.of(context).size;

    //////////////////////////////////////////////////
    // FIXED DOUBLE TYPE
    //////////////////////////////////////////////////

    final double dialogWidth;

    if (size.width >= 1200) {
      dialogWidth = 800.0;
    } else if (size.width >= 900) {
      dialogWidth = 700.0;
    } else if (size.width >= 700) {
      dialogWidth = 650.0;
    } else {
      dialogWidth = double.infinity;
    }

    return Dialog(
      backgroundColor:
          Colors.transparent,
      insetPadding:
          const EdgeInsets.all(16),
      elevation: 20,
      child: Container(
        width: dialogWidth,
        height: size.height * 0.92,
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E1E1E)
              : Colors.white,
          borderRadius:
              BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 25,
              spreadRadius: 2,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            //////////////////////////////////////////////////
            // HEADER BAR
            //////////////////////////////////////////////////

            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              decoration:
                  const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF42A5F5),
                  ],
                ),
                borderRadius:
                    BorderRadius.vertical(
                  top: Radius.circular(
                    30,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.receipt_long,
                    color: Colors.white,
                  ),

                  const SizedBox(width: 10),

                  const Expanded(
                    child: Text(
                      'Receipt Preview',
                      style: TextStyle(
                        color:
                            Colors.white,
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  IconButton(
                    tooltip:
                        'Close Receipt',
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pop();
                    },
                    icon: const Icon(
                      Icons.close,
                      color:
                          Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            //////////////////////////////////////////////////
            // RECEIPT BODY
            //////////////////////////////////////////////////

            Expanded(
              child:
                  SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.all(
                  18,
                ),
                child: Column(
                  children: [
                    ReceiptHeader(
                      receipt: receipt,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    ReceiptInfoCard(
                      receipt: receipt,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    ReceiptCustomerCard(
                      receipt: receipt,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    ReceiptItemsTable(
                      receipt: receipt,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    ReceiptPaymentCard(
                      receipt: receipt,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    ReceiptTotalCard(
                      receipt: receipt,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    ReceiptFooter(
                      receipt: receipt,
                    ),

                    const SizedBox(
                      height: 24,
                    ),
                  ],
                ),
              ),
            ),

            //////////////////////////////////////////////////
            // ACTION BAR
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(
                18,
              ),
              decoration:
                  BoxDecoration(
                color: isDark
                    ? const Color(
                        0xFF252525,
                      )
                    : Colors.grey.shade50,
                border: Border(
                  top: BorderSide(
                    color: Colors
                        .grey.shade300,
                  ),
                ),
                borderRadius:
                    const BorderRadius
                        .vertical(
                  bottom:
                      Radius.circular(
                    30,
                  ),
                ),
              ),
              child: ReceiptActions(
                receipt: receipt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

