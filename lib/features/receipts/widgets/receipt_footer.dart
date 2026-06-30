
import 'package:flutter/material.dart';

import '../../settings/services/settings_service.dart';
import '../models/receipt_model.dart';

class ReceiptFooter extends StatefulWidget {
  final ReceiptModel receipt;

  const ReceiptFooter({
    super.key,
    required this.receipt,
  });

  @override
  State<ReceiptFooter> createState() =>
      _ReceiptFooterState();
}

class _ReceiptFooterState
    extends State<ReceiptFooter> {
  String footerMessage =
      'Thank you for your business';

  String companyName = '';
  String ownerName = '';
  String phone = '';
  String address = '';
  String email = '';
  String taxNumber = '';

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings =
          await SettingsService
              .getBusinessSettings();

      if (!mounted) return;

      setState(() {
        footerMessage =
            settings['receiptFooter']
                    ?.toString() ??
                'Thank you for your business';

        companyName =
            settings['shopName']
                    ?.toString() ??
                '';

        ownerName =
            settings['ownerName']
                    ?.toString() ??
                '';

        phone =
            settings['phone']
                    ?.toString() ??
                '';

        address =
            settings['address']
                    ?.toString() ??
                '';

        email =
            settings['email']
                    ?.toString() ??
                '';

        taxNumber =
            settings['taxNumber']
                    ?.toString() ??
                '';

        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  bool get _isCreditSale =>
      widget.receipt.balance > 0;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox.shrink();
    }

    final bool isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF2A2A2A)
            : Colors.grey.shade50,
        borderRadius:
            BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.05,
            ),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [

          //////////////////////////////////////////////////
          // THANK YOU SECTION
          //////////////////////////////////////////////////

          Icon(
            _isCreditSale
                ? Icons.schedule
                : Icons.favorite,
            color: _isCreditSale
                ? Colors.orange
                : Colors.red,
            size: 32,
          ),

          const SizedBox(height: 10),

          Text(
            footerMessage,
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Divider(
            color: Colors.grey.shade300,
          ),

          const SizedBox(height: 15),

          //////////////////////////////////////////////////
          // BUSINESS INFORMATION
          //////////////////////////////////////////////////

          if (companyName.isNotEmpty)
            Text(
              companyName,
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 16,
              ),
            ),

          if (ownerName.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.only(
                top: 4,
              ),
              child: Text(
                ownerName,
                textAlign:
                    TextAlign.center,
              ),
            ),

          if (address.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.only(
                top: 4,
              ),
              child: Text(
                address,
                textAlign:
                    TextAlign.center,
              ),
            ),

          if (phone.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.only(
                top: 4,
              ),
              child: Text(
                phone,
                textAlign:
                    TextAlign.center,
              ),
            ),

          if (email.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.only(
                top: 4,
              ),
              child: Text(
                email,
                textAlign:
                    TextAlign.center,
              ),
            ),

          if (taxNumber.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.only(
                top: 4,
              ),
              child: Text(
                'TIN: $taxNumber',
                textAlign:
                    TextAlign.center,
                style: const TextStyle(
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // CUSTOMER NOTICE
          //////////////////////////////////////////////////

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(
              14,
            ),
            decoration: BoxDecoration(
              color:
                  Colors.blue.shade50,
              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),
            child: const Text(
              'Please keep this receipt for warranty claims, exchanges, refunds, accounting records, and future reference.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(height: 15),

          //////////////////////////////////////////////////
          // TRANSACTION STATUS
          //////////////////////////////////////////////////

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: _isCreditSale
                  ? Colors.orange
                  : Colors.green,
              borderRadius:
                  BorderRadius.circular(
                30,
              ),
            ),
            child: Text(
              _isCreditSale
                  ? 'BALANCE PENDING'
                  : 'TRANSACTION COMPLETED',
              style: const TextStyle(
                color: Colors.white,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _isCreditSale
                ? 'Customer still has an outstanding balance.'
                : 'Payment has been received successfully.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: _isCreditSale
                  ? Colors.orange
                  : Colors.green,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // RECEIPT STATS
          //////////////////////////////////////////////////

          Row(
            children: [
              Expanded(
                child: _statCard(
                  'Items',
                  '${widget.receipt.itemCount}',
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _statCard(
                  'Qty',
                  widget.receipt
                      .totalQuantity
                      .toStringAsFixed(0),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // POWERED BY
          //////////////////////////////////////////////////

          const Text(
            'Powered by GILBATECH POS',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius:
            BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

