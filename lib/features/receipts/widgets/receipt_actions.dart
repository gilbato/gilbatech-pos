
import 'package:flutter/material.dart';

import '../models/receipt_model.dart';

import '../services/receipt_pdf_service.dart';
import '../services/receipt_share_service.dart';
import '../services/thermal_print_service.dart';

class ReceiptActions extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptActions({
    super.key,
    required this.receipt,
  });

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        //////////////////////////////////////////////////
        // ACTION BUTTONS
        //////////////////////////////////////////////////

        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment:
              WrapAlignment.center,
          children: [
            //////////////////////////////////////////////////
// PRINT
//////////////////////////////////////////////////

_actionButton(
  icon: Icons.print,
  label: 'Print',
  onPressed: () async {

    final success =
        await ThermalPrintService
            .printReceiptModel(
          receipt,
        );

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(

        content: Text(

          success
              ? 'Receipt printed successfully'
              : 'No thermal printer connected',

        ),

      ),

    );
  },
),
            //////////////////////////////////////////////////
            // PDF
            //////////////////////////////////////////////////

            _actionButton(
              icon:
                  Icons.picture_as_pdf,
              label: 'PDF',
              onPressed: () async {
                await ReceiptPdfService
                    .exportReceipt(
                  receipt,
                );
              },
            ),

            //////////////////////////////////////////////////
            // SHARE
            //////////////////////////////////////////////////

            _actionButton(
              icon: Icons.share,
              label: 'Share',
              onPressed: () async {
                await ReceiptShareService
                    .shareReceipt(
                  receipt,
                );
              },
            ),

            //////////////////////////////////////////////////
// REPRINT
//////////////////////////////////////////////////

_actionButton(
  icon: Icons.receipt_long,
  label: 'Reprint',
  onPressed: () async {

    final success =
        await ThermalPrintService
            .reprintReceipt(
          receipt,
        );

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(

        content: Text(

          success
              ? 'Receipt reprinted successfully'
              : 'No thermal printer connected',

        ),

      ),

    );
  },
),
          ],
        ),

        const SizedBox(
          height: 16,
        ),

        //////////////////////////////////////////////////
        // CLOSE
        //////////////////////////////////////////////////

        SizedBox(
          width:
              double.infinity,
          child:
              OutlinedButton.icon(
            icon: const Icon(
              Icons.close,
            ),
            label: const Text(
              'Close',
            ),
            style:
                OutlinedButton.styleFrom(
              minimumSize:
                  const Size
                      .fromHeight(
                48,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius
                        .circular(
                  14,
                ),
              ),
            ),
            onPressed: () {
              Navigator.pop(
                context,
              );
            },
          ),
        ),
      ],
    );
  }

  //////////////////////////////////////////////////
  // ACTION BUTTON
  //////////////////////////////////////////////////

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Future<void>
        Function() onPressed,
  }) {
    return SizedBox(
      width: 120,
      height: 48,
      child:
          ElevatedButton.icon(
        icon: Icon(
          icon,
          size: 18,
        ),
        label: Text(
          label,
          overflow:
              TextOverflow
                  .ellipsis,
        ),
        style:
            ElevatedButton.styleFrom(
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius
                    .circular(
              14,
            ),
          ),
        ),
        onPressed: () async {
          try {
            await onPressed();
          } catch (e) {
            debugPrint(
              '[Receipt Action] $e',
            );
          }
        },
      ),
    );
  }
}

