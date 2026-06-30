
import 'dart:async';


import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/receipt_model.dart';
import '../utils/whatsapp_receipt_helper.dart';
import '../../sales/models/sale_model.dart';
import 'receipt_builder_service.dart';

class ReceiptShareService {
  ReceiptShareService._();

  //////////////////////////////////////////////////
  // SHARE LOCK
  //////////////////////////////////////////////////

  static Completer<void>? _shareLock;

  //////////////////////////////////////////////////
  // DUPLICATE PROTECTION
  //////////////////////////////////////////////////

  static String _lastHash = '';

  static DateTime? _lastShareTime;

  static const Duration duplicateWindow =
      Duration(seconds: 3);

  //////////////////////////////////////////////////
  // SHARE HISTORY
  //////////////////////////////////////////////////

  static final List<String> _shareHistory = [];

  //////////////////////////////////////////////////
  // PHONE CLEANING
  //////////////////////////////////////////////////

  static String cleanPhone(
    String phone,
  ) {
    return phone
        .replaceAll('+', '')
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll(
          RegExp(r'[^0-9]'),
          '',
        );
  }

  //////////////////////////////////////////////////
  // PHONE VALIDATION
  //////////////////////////////////////////////////

  static bool isValidPhone(
    String phone,
  ) {
    final value =
        cleanPhone(phone);

    return RegExp(
      r'^[1-9][0-9]{7,14}$',
    ).hasMatch(value);
  }

  //////////////////////////////////////////////////
  // RECEIPT VALIDATION
  //////////////////////////////////////////////////

  static void validateReceipt(
    ReceiptModel receipt,
  ) {
    if (receipt.receiptNo.trim().isEmpty) {
      throw Exception(
        'Receipt number missing.',
      );
    }

    if (receipt.items.isEmpty) {
      throw Exception(
        'Receipt contains no items.',
      );
    }

    if (receipt.total <= 0) {
      throw Exception(
        'Invalid receipt total.',
      );
    }
  }

  //////////////////////////////////////////////////
  // DUPLICATE CHECK
  //////////////////////////////////////////////////

  static bool isDuplicate({
    required String phone,
    required String text,
  }) {
    final hash =
        '${phone.trim()}_${text.hashCode}';

    final now =
        DateTime.now();

    if (_lastHash != hash) {
      _lastHash = hash;
      _lastShareTime = now;
      return false;
    }

    if (_lastShareTime == null) {
      _lastShareTime = now;
      return false;
    }

    final elapsed =
        now.difference(
      _lastShareTime!,
    );

    if (elapsed <
        duplicateWindow) {
      return true;
    }

    _lastShareTime = now;

    return false;
  }

  //////////////////////////////////////////////////
  // SHARE LOCK
  //////////////////////////////////////////////////

  static void _beginShare() {
    if (_shareLock != null) {
      throw Exception(
        'Another share operation is already running.',
      );
    }

    _shareLock = Completer<void>();
  }

  static void _endShare() {
    _shareLock?.complete();
    _shareLock = null;
  }

  //////////////////////////////////////////////////
  // LOG SHARE
  //////////////////////////////////////////////////

  static void logShare(
    String receiptNo,
  ) {
    _shareHistory.add(
      '${DateTime.now()}_$receiptNo',
    );
  }

  //////////////////////////////////////////////////
  // WHATSAPP URI
  //////////////////////////////////////////////////

  static Uri buildWhatsAppUri({
    required String phone,
    required String text,
  }) {
    final cleaned =
        cleanPhone(phone);

    return Uri.parse(
      'https://wa.me/$cleaned?text=${Uri.encodeComponent(text)}',
    );
  }

  //////////////////////////////////////////////////
  // SHARE TO WHATSAPP
  //////////////////////////////////////////////////

  static Future<void>
      shareToWhatsApp({
    required String phone,
    required String receipt,
  }) async {
    if (!isValidPhone(phone)) {
      throw Exception(
        'Invalid phone number.',
      );
    }

    if (receipt.trim().isEmpty) {
      throw Exception(
        'Receipt is empty.',
      );
    }

    if (isDuplicate(
      phone: phone,
      text: receipt,
    )) {
      throw Exception(
        'Duplicate share blocked.',
      );
    }

    _beginShare();

    try {
      final uri =
          buildWhatsAppUri(
        phone: phone,
        text: receipt,
      );

      if (
        await canLaunchUrl(uri)
      ) {
        await launchUrl(
          uri,
          mode: LaunchMode
              .externalApplication,
        );
      } else {
        throw Exception(
          'WhatsApp unavailable.',
        );
      }
    } finally {
      _endShare();
    }
  }

  //////////////////////////////////////////////////
  // SMS
  //////////////////////////////////////////////////

  static Future<void> shareViaSms({
    required String phone,
    required String message,
  }) async {
    final uri = Uri(
      scheme: 'sms',
      path: cleanPhone(phone),
      queryParameters: {
        'body': message,
      },
    );

    await launchUrl(uri);
  }

  //////////////////////////////////////////////////
  // EMAIL
  //////////////////////////////////////////////////

  static Future<void> shareByEmail({
    required String email,
    required ReceiptModel receipt,
  }) async {
    validateReceipt(receipt);

    final body =
    await WhatsAppReceiptHelper.generate(
  receipt,
);

    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject':
            'Receipt ${receipt.receiptNo}',
        'body': body,
      },
    );

    await launchUrl(uri);
  }

  //////////////////////////////////////////////////
  // GENERIC SHARE
  //////////////////////////////////////////////////

  static Future<void> shareReceipt(
    ReceiptModel receipt,
  ) async {
    validateReceipt(receipt);

    final message =
        await WhatsAppReceiptHelper.generate(
      receipt,
    );

    await Share.share(
      message,
      subject:
          'Sales Receipt ${receipt.receiptNo}',
    );

    logShare(
      receipt.receiptNo,
    );
  }

  //////////////////////////////////////////////////
  // SHARE CUSTOMER RECEIPT
  //////////////////////////////////////////////////

  static Future<void>
      shareReceiptToCustomer({
    required String phone,
    required ReceiptModel receipt,
  }) async {
    validateReceipt(receipt);

    final text =
        await WhatsAppReceiptHelper.generate(
      receipt,
    );

    await shareToWhatsApp(
      phone: phone,
      receipt: text,
    );

    logShare(
      receipt.receiptNo,
    );
  }

  //////////////////////////////////////////////////
  // MANAGER RECEIPT
  //////////////////////////////////////////////////

  static Future<void>
      shareManagerReceipt(
    ReceiptModel receipt,
  ) async {
    validateReceipt(receipt);

    final report = '''

RECEIPT
${receipt.receiptNo}

SALES
${receipt.total}

PROFIT
${receipt.profit}

MARGIN
${receipt.profitMargin.toStringAsFixed(2)}%

ITEMS
${receipt.itemCount}

''';

    await Share.share(
      report,
      subject:
          'Manager Receipt Report',
    );
  }

  //////////////////////////////////////////////////
  // PROFIT SUMMARY
  //////////////////////////////////////////////////

  static Future<void>
      shareProfitSummary(
    ReceiptModel receipt,
  ) async {
    final report = '''

Receipt:
${receipt.receiptNo}

Revenue:
${receipt.total}

Profit:
${receipt.profit}

Margin:
${receipt.profitMargin.toStringAsFixed(2)}%

''';

    await Share.share(
      report,
      subject:
          'Profit Summary',
    );
  }

  //////////////////////////////////////////////////
  // PDF
  //////////////////////////////////////////////////

  static Future<void>
      sharePdfReceipt(
    String path,
  ) async {
    await Share.shareXFiles(
      [
        XFile(path),
      ],
      text:
          'Sales Receipt',
    );
  }

  //////////////////////////////////////////////////
// SHARE CUSTOM MESSAGE
//////////////////////////////////////////////////

static Future<void> shareMessage({
  required String phone,
  required String message,
}) async {

  if (message.trim().isEmpty) {
    throw Exception(
      'Message is empty.',
    );
  }

  await shareToWhatsApp(
    phone: phone,
    receipt: message,
  );
}

  //////////////////////////////////////////////////
  // SALE RECEIPT
  //////////////////////////////////////////////////

  static Future<void>
      shareSaleReceipt({
    required SaleModel sale,
  }) async {
    final receipt =
        ReceiptBuilderService.build(
      sale,
    );

    await shareReceipt(
      receipt,
    );
  }

  //////////////////////////////////////////////////
  // WHATSAPP AVAILABLE
  //////////////////////////////////////////////////

  static Future<bool>
      isWhatsAppAvailable() async {
    try {
      return await canLaunchUrl(
        Uri.parse(
          'https://wa.me/',
        ),
      );
    } catch (_) {
      return false;
    }
  }
}

