import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';

//////////////////////////////////////////////////
// REFUNDS
//////////////////////////////////////////////////

import '../models/refund_item_model.dart';
import '../models/refund_request_model.dart';
import '../models/refund_summary_model.dart';

import '../services/partial_refund_service.dart';
import '../services/refund_processing_service.dart';
import '../../sales/widgets/manager_pin_dialog.dart';
//////////////////////////////////////////////////
// RECEIPTS
//////////////////////////////////////////////////



import '../services/refund_receipt_service.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import '../widgets/refund_sale_header.dart';
import '../widgets/refund_items_section.dart';
import '../widgets/refund_summary_card.dart';
import '../widgets/refund_reason_card.dart';
import '../widgets/refund_options_card.dart';
import '../widgets/refund_action_bar.dart';

class RefundCreateScreen extends StatefulWidget {
  final SaleModel sale;
  final String currentUserId;
  final String currentUserName;
  final String currentUserRole;

  const RefundCreateScreen({
    super.key,
    required this.sale,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserRole,
  });

  @override
  State<RefundCreateScreen> createState() => _RefundCreateScreenState();
}

class _RefundCreateScreenState extends State<RefundCreateScreen> {
//////////////////////////////////////////////////
// CONTROLLERS
//////////////////////////////////////////////////

  final TextEditingController reasonController = TextEditingController();

  final ScrollController scrollController = ScrollController();

//////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

  late List<RefundItemModel> items;

  late RefundSummaryModel summary;

//////////////////////////////////////////////////
// OPTIONS
//////////////////////////////////////////////////

  bool restoreInventory = true;

  bool reverseCustomerCredit = true;

//////////////////////////////////////////////////
// APPROVAL
//////////////////////////////////////////////////

  bool approved = false;

  String approvedBy = '';

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

  bool processing = false;

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    _initialize();
  }

//////////////////////////////////////////////////
// DISPOSE
//////////////////////////////////////////////////

  @override
  void dispose() {
    reasonController.dispose();

    scrollController.dispose();

    super.dispose();
  }

//////////////////////////////////////////////////
// INITIALIZE
//////////////////////////////////////////////////

void _initialize() {
  items = PartialRefundService.buildItems(
    widget.sale,
  );

  _recalculateSummary();
}

//////////////////////////////////////////////////
// SUMMARY
//////////////////////////////////////////////////

  void _recalculateSummary() {
    summary = PartialRefundService.buildSummary(
      items,
      reverseCustomerCredit,
    );
  }

//////////////////////////////////////////////////
// SAFE SETSTATE
//////////////////////////////////////////////////

  void _refresh() {
    if (!mounted) {
      return;
    }

    setState(() {
      _recalculateSummary();
    });
  }

//////////////////////////////////////////////////
// UPDATE QUANTITY
//////////////////////////////////////////////////

  void _updateQuantity(
    int index,
    int quantity,
  ) {
    items[index] = PartialRefundService.updateQuantity(
      item: items[index],
      quantity: quantity,
    );

    _refresh();
  }

//////////////////////////////////////////////////
// TOGGLE INVENTORY
//////////////////////////////////////////////////

  void _toggleRestoreInventory(
    bool value,
  ) {
    restoreInventory = value;

    items = items
        .map(
          (item) => item.copyWith(
            restoreInventory: value,
          ),
        )
        .toList();

    _refresh();
  }

//////////////////////////////////////////////////
// TOGGLE CREDIT
//////////////////////////////////////////////////

  void _toggleReverseCredit(
    bool value,
  ) {
    reverseCustomerCredit = value;

    _refresh();
  }

//////////////////////////////////////////////////
// BUILD REQUEST
//////////////////////////////////////////////////

  RefundRequestModel _buildRequest() {
    return PartialRefundService.buildRequest(
      //////////////////////////////////////////////////
      // SALE
      //////////////////////////////////////////////////

      sale: widget.sale,

      //////////////////////////////////////////////////
      // ITEMS
      //////////////////////////////////////////////////

      items: items,

      //////////////////////////////////////////////////
      // CASHIER
      //////////////////////////////////////////////////

      cashierId: widget.currentUserId,

      cashierName: widget.currentUserName,

      cashierRole: widget.currentUserRole,

      //////////////////////////////////////////////////
      // REFUND
      //////////////////////////////////////////////////

      reason: reasonController.text.trim(),

      //////////////////////////////////////////////////
      // OPTIONS
      //////////////////////////////////////////////////

      reverseCustomerCredit: reverseCustomerCredit,

      //////////////////////////////////////////////////
      // APPROVAL
      //////////////////////////////////////////////////

      approved: approved,

      approvedBy: approvedBy,

      //////////////////////////////////////////////////
      // DATE
      //////////////////////////////////////////////////

      createdAt: DateTime.now(),
    );
  }
  //////////////////////////////////////////////////
// VALIDATION
//////////////////////////////////////////////////

  bool get _canProcess {
    return PartialRefundService.hasRefundItems(items) &&
        reasonController.text.trim().isNotEmpty &&
        !processing;
  }

//////////////////////////////////////////////////
// CONFIRM REFUND
//////////////////////////////////////////////////

  Future<bool> _confirmRefund() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Confirm Refund',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Products : ${summary.totalProducts}',
              ),
              Text(
                'Quantity : ${summary.totalQuantity}',
              ),
              const SizedBox(height: 10),
              Text(
                'Refund : ${summary.refundAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Do you want to continue?',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Confirm',
              ),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

//////////////////////////////////////////////////
// PROCESS REFUND
//////////////////////////////////////////////////

  Future<void> _processRefund() async {
    //////////////////////////////////////////////////
    // ALREADY PROCESSING
    //////////////////////////////////////////////////

    if (processing) {
      return;
    }

    //////////////////////////////////////////////////
    // VALIDATION
    //////////////////////////////////////////////////

    if (!_canProcess) {
      _showError(
        'Please select items and enter a refund reason.',
      );
      return;
    }

    if (summary.totalProducts == 0) {
      _showError(
        'No refund items selected.',
      );
      return;
    }

    //////////////////////////////////////////////////
    // CONFIRM REFUND
    //////////////////////////////////////////////////

    final confirmed = await _confirmRefund();

    if (!confirmed) {
      return;
    }

    //////////////////////////////////////////////////
// MANAGER APPROVAL
//////////////////////////////////////////////////

if (!mounted) {
  return;
}

if (widget.currentUserRole.toLowerCase() == 'cashier') {
  final managerApproved = await ManagerPinDialog.show(
    context,
    permission:
        'Manager approval is required before processing a refund.',
  );

  if (!managerApproved) {
    return;
  }

  approved = true;
  approvedBy = 'Manager';
}

    //////////////////////////////////////////////////
    // START PROCESSING
    //////////////////////////////////////////////////

    if (mounted) {
      setState(() {
        processing = true;
      });
    }

    try {
      //////////////////////////////////////////////////
      // BUILD REQUEST
      //////////////////////////////////////////////////

      final request = _buildRequest();

      //////////////////////////////////////////////////
      // PROCESS REFUND
      //////////////////////////////////////////////////

      await RefundProcessingService.process(
        sale: widget.sale,
        request: request,
      );

//////////////////////////////////////////////////
// SUCCESS
//////////////////////////////////////////////////

if (!mounted) {
  return;
}

await _showSuccess();

if (!mounted) {
  return;
}

Navigator.pop(
  context,
  true,
);
    } catch (e, stackTrace) {
      debugPrint(
        '[REFUND ERROR] $e',
      );

      debugPrint(
        stackTrace.toString(),
      );

      if (mounted) {
        _showError(
          e.toString(),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          processing = false;
        });
      }
    }
  }
//////////////////////////////////////////////////
// SUCCESS
//////////////////////////////////////////////////

  Future<void> _showSuccess() async {
    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 48,
          ),
          title: const Text(
            'Refund Successful',
          ),
          content: Text(
            'Refunded ${summary.totalProducts} product(s).\n\n'
            'Total Refund\n'
            '${summary.refundAmount.toStringAsFixed(2)}',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                );
              },
              child: const Text(
                'Done',
              ),
            ),
          ],
        );
      },
    );
  }

//////////////////////////////////////////////////
// ERROR
//////////////////////////////////////////////////

  void _showError(
    String message,
  ) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

//////////////////////////////////////////////////
// PREVIEW RECEIPT
//////////////////////////////////////////////////

  Future<void> _previewReceipt() async {
    try {
      final request = _buildRequest();

      final receipt = RefundReceiptService.build(
        sale: widget.sale,
        request: request,
      );

      if (!mounted) {
        return;
      }

      await showDialog(
  context: context,
  builder: (_) => AlertDialog(
    title: const Text('Refund Receipt'),
    content: SingleChildScrollView(
      child: SelectableText(receipt),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  ),
);
    } catch (e) {
      _showError(
        e.toString(),
      );
    }
  }

//////////////////////////////////////////////////
// CANCEL
//////////////////////////////////////////////////

  void _cancel() {
    Navigator.pop(
      context,
    );
  }

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
//////////////////////////////////////////////////
// APP BAR
//////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          tooltip: 'Back',
          onPressed: processing ? null : _cancel,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Process Refund',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.sale.customerName.isEmpty
                  ? widget.sale.receiptNumber
                  : '${widget.sale.receiptNumber} • ${widget.sale.customerName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          //////////////////////////////////////////////////
          // PREVIEW RECEIPT
          //////////////////////////////////////////////////

          IconButton(
            tooltip: 'Preview Receipt',
            icon: const Icon(
              Icons.receipt_long_outlined,
            ),
            onPressed: processing ? null : _previewReceipt,
          ),

          //////////////////////////////////////////////////
// REFRESH
//////////////////////////////////////////////////

          IconButton(
            tooltip: 'Reload',
            icon: const Icon(
              Icons.refresh,
            ),
            onPressed: processing
                ? null
                : () async {
                  _initialize();
                  },
          ),

          const SizedBox(width: 8),
        ],
      ),
      //////////////////////////////////////////////////
      // ACTION BAR
      //////////////////////////////////////////////////

      bottomNavigationBar: RefundActionBar(
        processing: processing,
        refundAmount: summary.refundAmount,
        onCancel: _cancel,
        onPreview: _previewReceipt,
        onProcess: _processRefund,
      ),

      //////////////////////////////////////////////////
      // BODY
      //////////////////////////////////////////////////

      body: SafeArea(
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //////////////////////////////////////////////////
              // SALE HEADER
              //////////////////////////////////////////////////

              RefundSaleHeader(
                sale: widget.sale,
              ),

              const SizedBox(height: 20),

              //////////////////////////////////////////////////
              // ITEMS
              //////////////////////////////////////////////////

              RefundItemsSection(
                items: items,
                onQuantityChanged: _updateQuantity,
              ),

              const SizedBox(height: 20),

              //////////////////////////////////////////////////
              // SUMMARY
              //////////////////////////////////////////////////

              RefundSummaryCard(
                summary: summary,
              ),

              const SizedBox(height: 20),

              //////////////////////////////////////////////////
              // OPTIONS
              //////////////////////////////////////////////////

              RefundOptionsCard(
                restoreInventory: restoreInventory,
                reverseCustomerCredit: reverseCustomerCredit,
                onRestoreInventoryChanged: _toggleRestoreInventory,
                onReverseCustomerCreditChanged: _toggleReverseCredit,
              ),

              const SizedBox(height: 20),

              //////////////////////////////////////////////////
              // REASON
              //////////////////////////////////////////////////

              RefundReasonCard(
                controller: reasonController,
              ),

              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }
}
