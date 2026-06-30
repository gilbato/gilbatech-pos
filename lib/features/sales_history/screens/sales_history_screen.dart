import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';
import '../../sales_history/screens/sale_details_screen.dart';

//////////////////////////////////////////////////
// HISTORY
//////////////////////////////////////////////////

import '../services/sales_history_service.dart';
import '../widgets/sales_history_card.dart';
import '../widgets/sales_history_filter_bar.dart';
import '../widgets/sales_history_summary.dart';

//////////////////////////////////////////////////
// REFUNDS
//////////////////////////////////////////////////

import '../../refunds/services/refund_service.dart';

//////////////////////////////////////////////////
// RECEIPTS
//////////////////////////////////////////////////

import '../../receipts/services/receipt_share_service.dart';

//////////////////////////////////////////////////
// SECURITY
//////////////////////////////////////////////////

import '../../sales/widgets/manager_pin_dialog.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';


class SalesHistoryScreen extends StatefulWidget {

final String currentUserId;
final String currentUserName;
final String currentUserRole;

const SalesHistoryScreen({

super.key,

required this.currentUserId,
required this.currentUserName,
required this.currentUserRole,

});

@override
State<SalesHistoryScreen>
createState()=>

_SalesHistoryScreenState();

}

class _SalesHistoryScreenState
extends State<SalesHistoryScreen>{

//////////////////////////////////////////////////
// CONTROLLERS
//////////////////////////////////////////////////

final searchController=
TextEditingController();

//////////////////////////////////////////////////
// DATA
//////////////////////////////////////////////////

List<SaleModel> sales=[];

List<SaleModel>
filteredSales=[];

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

String currency='';

String shopName=
'GilbaTech POS';

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

bool isLoading=true;

String selectedFilter=
'ALL';

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

super.initState();

initialize();

}

@override
void dispose(){

searchController.dispose();

super.dispose();

}

//////////////////////////////////////////////////
// INITIALIZE
//////////////////////////////////////////////////

Future<void>
initialize()
async{

await loadSettings();

await loadSales();

}

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

Future<void>
loadSettings()
async{

try{

final business=

await SettingsService
.getBusinessSettings();

final currencyData=

await SettingsService
.getCurrencySettings();

if(
!context.mounted
){
return;
}

setState((){

shopName=

business[
'shopName'
]

??

'GilbaTech POS';

currency=

currencyData[
'currencySymbol'
]

??

'TSh';

});

}catch(_){}

}

//////////////////////////////////////////////////
// MONEY
//////////////////////////////////////////////////

String money(
double value,
){

return

'$currency '

'${NumberFormat(
"#,##0.00",
).format(
value,
)}';

}

//////////////////////////////////////////////////
// LOAD
//////////////////////////////////////////////////

Future<void>
loadSales()
async{

try{

if(!context.mounted){
return;
}

setState((){

isLoading=true;

});

final loaded=

await SalesHistoryService
.getSales();

if(!mounted){
return;
}

setState((){

sales=loaded;

filteredSales=loaded;

isLoading=false;

});

}catch(e){

debugPrint(
'$e',
);

if(!mounted){
return;
}

setState((){

isLoading=false;

});

}
}

//////////////////////////////////////////////////
// REFRESH
//////////////////////////////////////////////////

void filterSales() {
  final query =
      searchController.text
          .toLowerCase()
          .trim();

  setState(() {
    filteredSales = sales.where((sale) {
      final matchesSearch =
          sale.receiptNumber
                  .toLowerCase()
                  .contains(query) ||
              sale.customerName
                  .toLowerCase()
                  .contains(query);

      if (selectedFilter == 'ALL') {
        return matchesSearch;
      }

      if (selectedFilter == 'REFUNDED') {
        return matchesSearch &&
            sale.isRefunded;
      }

      if (selectedFilter == 'VOIDED') {
        return matchesSearch &&
            sale.isVoided;
      }

      if (selectedFilter == 'HELD') {
        return matchesSearch &&
            sale.isHeld;
      }

      if (selectedFilter == 'CREDIT') {
  return matchesSearch &&
      (
        sale.balance > 0 ||
        sale.paymentMethod
            .toUpperCase()
            .contains('CREDIT')
      );
}

      return matchesSearch;
    }).toList();
  });
}

//////////////////////////////////////////////////
// ACTIONS
//////////////////////////////////////////////////

Future<void>
showSaleActions(
SaleModel sale,
)
async{

await showModalBottomSheet(

context:
context,

builder:
(_){

return SafeArea(

child:

Column(

mainAxisSize:
MainAxisSize.min,

children:[

ListTile(

leading:

const Icon(
Icons.receipt,
),

title:

const Text(
'Reprint Receipt',
),

onTap:(){

Navigator.pop(
context,
);

openSaleDetails(
sale,
);

},

),

ListTile(

leading:

const Icon(
Icons.share,
),

title:

const Text(
'Share WhatsApp Receipt',
),

onTap:() async {

Navigator.pop(
context,
);

try{

await ReceiptShareService
.shareSaleReceipt(

sale:sale,

);

}catch(e){

debugPrint(
'$e',
);

}

},

),

ListTile(

leading:

const Icon(
Icons.undo,
),

title:

const Text(
'Refund Sale',
),

onTap:() async {

Navigator.pop(
context,
);

final approved=

await ManagerPinDialog.show(

context,

permission:
'refund',

);

if(
!approved
){

return;

}

try{

await RefundService
.processRefund(

sale:sale,

cashierId:
widget.currentUserId,

cashierName:
widget.currentUserName,

cashierRole:
widget.currentUserRole,

refundAmount:
sale.total,

reason:
'Manual Refund',

refundedItems:
sale.cartItems,

approved:true,

approvedBy:
widget.currentUserName,

);

await AuditLogService
.logAction(

userId:
widget.currentUserId,

userName:
widget.currentUserName,

userRole:
widget.currentUserRole,

action:
'REFUND',

module:
'sales',

description:
sale.receiptNumber,

severity:
'warning',

);

await refresh();

}catch(e){

debugPrint(
'$e',
);

}

},

)

],

),

);

},

);

}

//////////////////////////////////////////////////
// DETAILS
//////////////////////////////////////////////////

Future<void>
openSaleDetails(
SaleModel sale,
)
async{

await Navigator.push(

context,

MaterialPageRoute(

builder:
(_)=>

SaleDetailsScreen(

sale:sale,

currentUserId:
widget.currentUserId,

currentUserName:
widget.currentUserName,

currentUserRole:
widget.currentUserRole,

),

),

);

await refresh();

}

//////////////////////////////////////////////////
// REFRESH
//////////////////////////////////////////////////

Future<void> refresh() async {
  await loadSales();
}

//////////////////////////////////////////////////
// NET SALES
//////////////////////////////////////////////////

double get netSales {

  return filteredSales.fold(
    0.0,
    (sum, sale) {

      if (sale.isRefunded || sale.isVoided) {
        return sum;
      }

      return sum + sale.total;

    },
  );

}


//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

return Scaffold(

backgroundColor:

DashboardConstants
.backgroundColor,

appBar:

AppBar(

title:

Text(
'$shopName History',
),

actions:[

IconButton(

icon:
const Icon(
Icons.refresh,
),

onPressed:
refresh,

)

],

),

body: isLoading

    ? const Center(
        child: CircularProgressIndicator(),
      )

    : Column(
        children: [

 //////////////////////////////////////////////////
// FILTER BAR
//////////////////////////////////////////////////

Padding(
  padding: const EdgeInsets.fromLTRB(
    16,
    16,
    16,
    8,
  ),
  child: SalesHistoryFilterBar(
    controller: searchController,
    selectedFilter: selectedFilter,

    onSearchChanged: (_) {
      filterSales();
    },

    onFilterChanged: (value) {
      setState(() {
        selectedFilter = value;
      });

      filterSales();
    },
  ),
),

//////////////////////////////////////////////////
// SUMMARY
//////////////////////////////////////////////////

Padding(
  padding: const EdgeInsets.symmetric(
    horizontal: 16,
  ),
  child: SalesHistorySummary(

    transactionCount:
        filteredSales.length,

    totalSales:
        netSales,

    currency:
        currency,

  ),
),

const SizedBox(
  height: 12,
),

//////////////////////////////////////////////////
// TRANSACTION COUNT
//////////////////////////////////////////////////

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Row(
    children: [

      const Icon(
        Icons.receipt_long,
        size: 18,
        color: Colors.blue,
      ),

      const SizedBox(width: 8),

      Expanded(
        child: Text(
          'Showing ${filteredSales.length} transaction${filteredSales.length == 1 ? '' : 's'}',
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      const SizedBox(width: 8),

      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$currency ${NumberFormat("#,##0.00").format(netSales)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ),
    ],
  ),
),
      

//////////////////////////////////////////////////
// SALES LIST
//////////////////////////////////////////////////

Expanded(
  child: filteredSales.isEmpty
      ? Center(
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 90,
                color: Colors.grey.shade400,
              ),

              const SizedBox(
                height: 16,
              ),

              const Text(
                'No Sales Found',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 8,
              ),

              Text(
                'No transactions match the selected filter.',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  color:
                      Colors.grey.shade600,
                ),
              ),
            ],
          ),
        )
      : RefreshIndicator(
          onRefresh: refresh,

          child: ListView.separated(
            physics:
                const AlwaysScrollableScrollPhysics(),

            padding:
                const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              20,
            ),

            itemCount:
                filteredSales.length,

            separatorBuilder:
                (_, __) =>
                    const SizedBox(
              height: 12,
            ),

            itemBuilder:
                (
              context,
              index,
            ) {
              final sale =
                  filteredSales[index];

              return SalesHistoryCard(
                sale: sale,

                //////////////////////////////////////////////////
                // CURRENCY FROM SETTINGS
                //////////////////////////////////////////////////

                currencySymbol:
                    currency,

                onTap: () {
                  showSaleActions(
                    sale,
                  );
                },
              );
            },
          ),
        ),
),

        ],
      ),

floatingActionButton:
    FloatingActionButton.extended(
  onPressed: refresh,
  icon: const Icon(
    Icons.refresh,
  ),
  label: const Text(
    'Refresh',
  ),
),

);

}

}