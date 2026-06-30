import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../settings/services/settings_service.dart';
import '../../settings/services/currency_settings_service.dart';

class CheckoutSummaryWidget
extends StatefulWidget {

  final int totalItems;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;

  const CheckoutSummaryWidget({

    super.key,

    required this.totalItems,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,

  });

  @override
  State<CheckoutSummaryWidget> createState() =>
      _CheckoutSummaryWidgetState();

}

class _CheckoutSummaryWidgetState
extends State<CheckoutSummaryWidget>{

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

String currency = '';

double taxPercentage = 18.0;

bool enableTax = true;

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

  super.initState();

  loadSettings();

}

//////////////////////////////////////////////////
// LOAD SETTINGS
//////////////////////////////////////////////////

Future<void> loadSettings() async {
  try {
    final currencySettings =
        await CurrencySettingsService
            .getCurrencySettings();

    final receiptSettings =
        await SettingsService
            .getReceiptSettings();

    if (!mounted) return;

    setState(() {
      currency =
          currencySettings[
              'currencySymbol'] ??
          'TSh';

      taxPercentage =
          (receiptSettings[
                      'taxPercentage'] ??
                  18.0)
              .toDouble();

      enableTax =
          receiptSettings[
                  'enableTax'] ??
              true;
    });
  } catch (_) {}
}

//////////////////////////////////////////////////
// FORMATTER
//////////////////////////////////////////////////

final NumberFormat _moneyFormatter =
    NumberFormat('#,##0.00');

//////////////////////////////////////////////////
// MONEY FORMAT
//////////////////////////////////////////////////

String money(
  double value,
) {
  return
      '$currency ${_moneyFormatter.format(value)}';
}

//////////////////////////////////////////////////
// SUMMARY ROW
//////////////////////////////////////////////////

Widget summaryRow({
  required String title,
  required String value,
  bool bold = false,
  Color? color,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(
      vertical: 8,
    ),
    child: Row(
      children: [

        //////////////////////////////////////////////////
        // TITLE
        //////////////////////////////////////////////////

        Expanded(
          flex: 4,
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold
                  ? FontWeight.bold
                  : FontWeight.w500,
              color: color,
            ),
          ),
        ),

        const SizedBox(
          width: 10,
        ),

        //////////////////////////////////////////////////
        // VALUE
        //////////////////////////////////////////////////

        Expanded(
          flex: 6,
          child: Align(
            alignment:
                Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment:
                  Alignment.centerRight,
              child: Text(
                value,
                textAlign:
                    TextAlign.right,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: bold
                      ? FontWeight.bold
                      : FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

final primary=

Theme.of(context)
.primaryColor;

return Container(

padding:

const EdgeInsets.all(
18,
),

decoration:

BoxDecoration(

color:
Colors.white,

borderRadius:

BorderRadius.circular(
16,
),

border:

Border.all(

color:
Colors.grey.shade300,

),

boxShadow:[

BoxShadow(

blurRadius:8,

offset:
const Offset(0,2),

color:

Colors.black
.withValues(
alpha:0.05,
),

),

],

),

child:

Column(

crossAxisAlignment:
CrossAxisAlignment.start,

children:[

//////////////////////////////////////////////////
// HEADER
//////////////////////////////////////////////////

const Row(

children:[

Icon(
Icons.receipt_long,
size:22,
),

SizedBox(
width:10,
),

Text(

'Checkout Summary',

style:

TextStyle(

fontSize:18,
fontWeight:
FontWeight.bold,

),

),

],

),

const SizedBox(
height:15,
),

Divider(
color:
Colors.grey.shade300,
),

//////////////////////////////////////////////////
// SUMMARY DETAILS
//////////////////////////////////////////////////

summaryRow(
  title: 'Total Items',
  value:
      '${widget.totalItems}',
),

summaryRow(
  title: 'Subtotal',
  value: money(
    widget.subtotal,
  ),
),

summaryRow(
  title: 'Discount',
  value:
      widget.discount > 0
          ? '- ${money(widget.discount)}'
          : money(0),
  color:
      widget.discount > 0
          ? Colors.red
          : Colors.grey,
),

summaryRow(
  title: 'Net Amount',
  value: money(
    widget.subtotal -
    widget.discount,
  ),
),


if (enableTax)
  summaryRow(
    title:
        'VAT (${taxPercentage.toStringAsFixed(0)}%)',
    value: money(
      widget.tax,
    ),
  ),

const SizedBox(
  height: 12,
),

Divider(
  color:
      Colors.grey.shade300,
  thickness: 1,
),

const SizedBox(
  height: 8,
),

//////////////////////////////////////////////////
// TOTAL BOX
//////////////////////////////////////////////////

Container(
  padding: const EdgeInsets.all(
    15,
  ),
  decoration: BoxDecoration(
    color: primary.withValues(
      alpha: 0.08,
    ),
    borderRadius:
        BorderRadius.circular(
      12,
    ),
    border: Border.all(
      color: primary.withValues(
        alpha: 0.20,
      ),
    ),
  ),
  child: Row(
    children: [

      //////////////////////////////////////////////////
      // ICON
      //////////////////////////////////////////////////

      Icon(
        Icons.account_balance_wallet,
        color: primary,
      ),

      const SizedBox(
        width: 10,
      ),

      //////////////////////////////////////////////////
      // LABEL
      //////////////////////////////////////////////////

      const Expanded(
        flex: 4,
        child: Text(
          'TOTAL',
          style: TextStyle(
            fontSize: 15,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),

      //////////////////////////////////////////////////
// TOTAL VALUE
//////////////////////////////////////////////////

Expanded(
  flex: 6,
  child: Align(
    alignment:
        Alignment.centerRight,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment:
          Alignment.centerRight,
      child: Text(
        money(
          widget.total,
        ),
        maxLines: 1,
        overflow:
            TextOverflow.visible,
        textAlign:
            TextAlign.right,
        style: TextStyle(
          fontSize: 20,
          fontWeight:
              FontWeight.bold,
          color: primary,
              ),
            ),
          ),
        ),
      ),
    ],
  ),
),

],

),

);

}

}