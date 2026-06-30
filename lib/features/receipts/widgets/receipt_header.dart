import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../settings/services/settings_service.dart';
import '../models/receipt_model.dart';

class ReceiptHeader extends StatefulWidget {
  final ReceiptModel receipt;

  const ReceiptHeader({
    super.key,
    required this.receipt,
  });

  @override
  State<ReceiptHeader> createState() =>
      _ReceiptHeaderState();
}

class _ReceiptHeaderState
    extends State<ReceiptHeader> {
  bool loading = true;

  String shopName =
      'GILBATECH POS';

  String ownerName = '';
  String address = '';
  String phone = '';
  String email = '';
  String taxNumber = '';
  String logoPath = '';

  bool showLogo = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final business =
          await SettingsService
              .getBusinessSettings();

      final receiptSettings =
          await SettingsService
              .getReceiptSettings();

      if (!mounted) return;

      setState(() {
        shopName =
            business['shopName']
                    ?.toString()
                    .trim() ??
                'GILBATECH POS';

        ownerName =
            business['ownerName']
                    ?.toString()
                    .trim() ??
                '';

        address =
            business['address']
                    ?.toString()
                    .trim() ??
                '';

        phone =
            business['phone']
                    ?.toString()
                    .trim() ??
                '';

        email =
            business['email']
                    ?.toString()
                    .trim() ??
                '';

        taxNumber =
            business['taxNumber']
                    ?.toString()
                    .trim() ??
                '';

        logoPath =
            business['logoPath']
                    ?.toString()
                    .trim() ??
                '';

        showLogo =
            receiptSettings[
                    'showLogoOnReceipt'] ==
                true;

        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  bool get isPaid =>
      widget.receipt.balance <= 0;

  String get statusText =>
      isPaid
          ? 'PAID'
          : 'CREDIT SALE';

  Color get statusColor =>
      isPaid
          ? Colors.green
          : Colors.orange;

  @override
  Widget build(
    BuildContext context,
  ) {
    if (loading) {
      return const SizedBox(
        height: 220,
        child: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(
          28,
        ),
        gradient:
            const LinearGradient(
          begin:
              Alignment.topLeft,
          end:
              Alignment.bottomRight,
          colors: [
            Color(0xFF1565C0),
            Color(0xFF42A5F5),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color:
                Colors.black26,
            blurRadius: 12,
            offset:
                Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          //////////////////////////////////////////////////
          // LOGO
          //////////////////////////////////////////////////

          if (showLogo &&
              logoPath.isNotEmpty &&
              File(
                logoPath,
              ).existsSync())
            CircleAvatar(
              radius: 50,
              backgroundColor:
                  Colors.white,
              backgroundImage:
                  FileImage(
                File(
                  logoPath,
                ),
              ),
            ),

          if (showLogo &&
              logoPath.isNotEmpty &&
              File(
                logoPath,
              ).existsSync())
            const SizedBox(
              height: 16,
            ),

          //////////////////////////////////////////////////
          // SHOP NAME
          //////////////////////////////////////////////////

          Text(
            shopName,
            textAlign:
                TextAlign.center,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
            style:
                const TextStyle(
              color:
                  Colors.white,
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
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
                maxLines: 2,
                overflow:
                    TextOverflow
                        .ellipsis,
                style:
                    const TextStyle(
                  color:
                      Colors.white70,
                ),
              ),
            ),

          const SizedBox(height: 8),

          const Text(
            'SALES RECEIPT',
            style: TextStyle(
              color:
                  Colors.white70,
              fontWeight:
                  FontWeight.w600,
              letterSpacing: 3,
            ),
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // BADGES
          //////////////////////////////////////////////////

          Wrap(
            alignment:
                WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              Container(
                constraints:
                    const BoxConstraints(
                  maxWidth: 220,
                ),
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration:
                    BoxDecoration(
                  color:
                      Colors.white24,
                  borderRadius:
                      BorderRadius.circular(
                    30,
                  ),
                ),
                child: Text(
                  widget.receipt
                      .receiptNo,
                  textAlign:
                      TextAlign.center,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      const TextStyle(
                    color:
                        Colors.white,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration:
                    BoxDecoration(
                  color:
                      statusColor,
                  borderRadius:
                      BorderRadius.circular(
                    30,
                  ),
                ),
                child: Text(
                  statusText,
                  style:
                      const TextStyle(
                    color:
                        Colors.white,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          //////////////////////////////////////////////////
          // CONTACTS
          //////////////////////////////////////////////////

          if (address.isNotEmpty)
            Text(
              address,
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                color:
                    Colors.white,
              ),
            ),

          if (phone.isNotEmpty)
            Text(
              phone,
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                color:
                    Colors.white,
              ),
            ),

          if (email.isNotEmpty)
            Text(
              email,
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                color:
                    Colors.white,
              ),
            ),

          if (taxNumber.isNotEmpty)
            Text(
              'TIN: $taxNumber',
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                color:
                    Colors.white,
              ),
            ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // INFO PANEL
          //////////////////////////////////////////////////

          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.all(
              14,
            ),
            decoration:
                BoxDecoration(
              color:
                  Colors.white12,
              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),
            child: Column(
              children: [
                _infoRow(
                  Icons.calendar_today,
                  'Date',
                  DateFormat(
                    'dd/MM/yyyy HH:mm',
                  ).format(
                    widget.receipt
                        .createdAt,
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                _infoRow(
                  Icons.person,
                  'Cashier',
                  widget.receipt
                      .cashier,
                ),

                const SizedBox(
                  height: 12,
                ),

                _infoRow(
                  Icons.shopping_bag,
                  'Items',
                  widget.receipt
                      .itemCount
                      .toString(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),

        const SizedBox(width: 10),

        Text(
          '$label:',
          style:
              const TextStyle(
            color:
                Colors.white70,
            fontWeight:
                FontWeight.w600,
          ),
        ),

        const Spacer(),

        Flexible(
          child: Text(
            value,
            textAlign:
                TextAlign.right,
            maxLines: 2,
            overflow:
                TextOverflow
                    .ellipsis,
            style:
                const TextStyle(
              color:
                  Colors.white,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}