import 'package:flutter/material.dart';
import '../../refunds/screens/refund_create_screen.dart';
//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';
import '../../settings/services/currency_settings_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_service.dart';

//////////////////////////////////////////////////
// REFUNDS
//////////////////////////////////////////////////



//////////////////////////////////////////////////
// RECEIPTS
//////////////////////////////////////////////////

import '../../receipts/screens/receipt_dialog.dart';
import '../../receipts/services/receipt_builder_service.dart';


//////////////////////////////////////////////////
// SHARING
//////////////////////////////////////////////////

import '../../receipts/services/receipt_share_service.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import '../widgets/sale_details_header.dart';
import '../widgets/transaction_kpi_strip.dart';
import '../widgets/transaction_items_section.dart';
import '../widgets/payment_intelligence_card.dart';
import '../widgets/customer_governance_card.dart';
import '../widgets/audit_timeline_card.dart';
import '../widgets/transaction_action_bar.dart';

class SaleDetailsScreen extends StatefulWidget {

  final SaleModel sale;
  final String currentUserId;
  final String currentUserName;
  final String currentUserRole;

  const SaleDetailsScreen({

    super.key,
    required this.sale,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserRole,

  });

  @override
  State<SaleDetailsScreen> createState() =>
      _SaleDetailsScreenState();

}

class _SaleDetailsScreenState
extends State<SaleDetailsScreen>{

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

String shopName = 'GilbaTech POS';
String currencySymbol = '';

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

  late SaleModel sale;

  bool isRefreshing=false;
  bool isRefunding=false;
  bool isVoiding=false;
  bool isSharing=false;

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

  @override
  void initState(){

    super.initState();

    sale=widget.sale;

    initialize();

  }

//////////////////////////////////////////////////
// SAFE STATE
//////////////////////////////////////////////////

  void safeSetState(
      VoidCallback fn
      ){

    if(!mounted){
      return;
    }

    setState(fn);

  }

//////////////////////////////////////////////////
// INITIALIZE
//////////////////////////////////////////////////

Future<void> initialize() async {
  try {
    final business =
        await SettingsService
            .getBusinessSettings();

    final currency =
        await CurrencySettingsService
            .getCurrencySettings();

    safeSetState(() {
      shopName =
          business['shopName'] ??
          'GilbaTech POS';

      currencySymbol =
          currency['currencySymbol'] ??
          'TSh';
    });
  } catch (e) {
    debugPrint(
      '[SaleDetailsScreen Init Error] $e',
    );
  }
}

//////////////////////////////////////////////////
// MESSAGE
//////////////////////////////////////////////////

  void showMessage(
      String text
      ){

    if(!mounted){
      return;
    }

    ScaffoldMessenger
        .of(context)
        .showSnackBar(

      SnackBar(

        content:
        Text(text),

      ),

    );

  }

//////////////////////////////////////////////////
// RELOAD
//////////////////////////////////////////////////

  Future<void> reloadSale() async {

    try{

      safeSetState(() {

        isRefreshing=true;

      });

      final updated=

      await SalesService
          .getSaleById(
        sale.id,
      );

      if(updated!=null){

        safeSetState(() {

          sale=updated;

        });

      }

    }

    finally{

      safeSetState(() {

        isRefreshing=false;

      });

    }

  }

//////////////////////////////////////////////////
// REPRINT
//////////////////////////////////////////////////

Future<void> reprintReceipt() async {

  try{

    if(!mounted){

      return;

    }

//////////////////////////////////////////////////
// BUILD RECEIPT
//////////////////////////////////////////////////

    final receipt =

    ReceiptBuilderService.build(
      sale,
    );

//////////////////////////////////////////////////
// SHOW RECEIPT
//////////////////////////////////////////////////

    await showDialog(

      context: context,

      builder: (_) {

        return ReceiptDialog(

          receipt:
          receipt,

        );

      },

    );

  }

  catch(e){

    debugPrint(

      '[Reprint Error] $e',

    );

    showMessage(

      'Receipt failed',

    );

  }

}

//////////////////////////////////////////////////
// SHARE
//////////////////////////////////////////////////

  Future<void> shareToWhatsApp() async {

    try{

      safeSetState(() {

        isSharing=true;

      });

      await ReceiptShareService
          .shareSaleReceipt(

        sale:sale,

      );

    }

    catch(_){

      showMessage(
          'Share failed'
      );

    }

    finally{

      safeSetState(() {

        isSharing=false;

      });

    }

  }

//////////////////////////////////////////////////
// VOID
//////////////////////////////////////////////////

  Future<void> voidSale() async {

    try{

      safeSetState(() {

        isVoiding=true;

      });

      await SalesService
          .voidSale(

        saleId:sale.id,

        approvedBy:
        widget.currentUserName,

      );

      await reloadSale();

      showMessage(
          'Sale voided'
      );

    }

    catch(e){

      showMessage(
        e.toString(),
      );

    }

    finally{

      safeSetState(() {

        isVoiding=false;

      });

    }

  }

//////////////////////////////////////////////////
// REFUND
//////////////////////////////////////////////////

Future<void> refundSale() async {

  final result = await Navigator.push<bool>(

    context,

    MaterialPageRoute(

      builder: (_) => RefundCreateScreen(

        sale: sale,

        currentUserId:
            widget.currentUserId,

        currentUserName:
            widget.currentUserName,

        currentUserRole:
            widget.currentUserRole,

      ),

    ),

  );

  if (result == true) {

    await reloadSale();

    showMessage(
      'Refund processed successfully',
    );

  }

}

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

  @override
  Widget build(
      BuildContext context
      ){

    return Scaffold(

      backgroundColor:
      DashboardConstants.backgroundColor,

      appBar:

      AppBar(

        title:
        Text(
          shopName,
        ),

        actions:[

          IconButton(

            onPressed:
            isRefreshing
                ? null
                : reloadSale,

            icon:
            const Icon(
              Icons.refresh,
            ),

          ),

        ],

      ),

      body:

      SingleChildScrollView(

        padding:
        const EdgeInsets.all(
          18,
        ),

        child:

        Column(

          children:[

            SaleDetailsHeader(
  receiptNumber: sale.receiptNumber,
  createdAt: sale.createdAt,
  total: sale.total,
  isRefunded: sale.isRefunded,
  isVoided: sale.isVoided,
  isHeld: sale.isHeld,
  balance: sale.balance,
  currencySymbol: currencySymbol,
),

const SizedBox(height: 25),

TransactionKpiStrip(
  total: sale.total,
  totalItems: sale.totalItems,
  balance: sale.balance,
  refundedAmount: sale.refundedAmount,
  currencySymbol: currencySymbol,
),

const SizedBox(height: 25),

TransactionItemsSection(
  items: sale.cartItems,
  currencySymbol: currencySymbol,
),

const SizedBox(height: 25),

PaymentIntelligenceCard(
  paymentMethod: sale.paymentMethod,
  total: sale.total,
  balance: sale.balance,
  refundedAmount: sale.refundedAmount,
  currencySymbol: currencySymbol,
),

const SizedBox(height: 25),

CustomerGovernanceCard(
  customerName: sale.customerName,
  customerPhone: sale.customerPhone,
  creditBalance: sale.balance,
  currencySymbol: currencySymbol,

  customerId: 'CUS-${sale.id}',

  customerSince:
      sale.createdAt.toString(),

  transactionCount: 1,

  lifetimeValue: sale.total,
),

const SizedBox(height: 25),

AuditTimelineCard(
  createdAt: sale.createdAt,
  isRefunded: sale.isRefunded,
  isVoided: sale.isVoided,
),

const SizedBox(height: 25),

TransactionActionBar(
  onReprint: reprintReceipt,
  onShareWhatsApp: shareToWhatsApp,
  onRefund: refundSale,
  onVoid: voidSale,
  isRefunding: isRefunding,
  isVoiding: isVoiding,
  isSharing: isSharing,
  isRefunded: sale.isRefunded,
  isVoided: sale.isVoided,
),
          ],

        ),

      ),

    );

  }

}