import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';
import '../../customers/services/customer_service.dart';

//////////////////////////////////////////////////
// INVENTORY
//////////////////////////////////////////////////

import '../../inventory/services/inventory_transaction_service.dart';

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////



//////////////////////////////////////////////////
// RECEIPTS
//////////////////////////////////////////////////

import '../../receipts/services/receipt_share_service.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_service.dart';

//////////////////////////////////////////////////
// REFUNDS
//////////////////////////////////////////////////

import '../enums/refund_status.dart';
import '../models/refund_model.dart';
import '../utils/refund_constants.dart';

class RefundService {

RefundService._();

//////////////////////////////////////////////////
// UUID
//////////////////////////////////////////////////

static const Uuid
_uuid=Uuid();

//////////////////////////////////////////////////
// OPEN BOX
//////////////////////////////////////////////////

static Future<Box<Map>>
openBox() async {

if(
!Hive.isBoxOpen(
RefundConstants.refundsBox,
)
){

return await Hive
.openBox<Map>(
RefundConstants.refundsBox,
);

}

return Hive.box<Map>(
RefundConstants.refundsBox,
);

}

//////////////////////////////////////////////////
// REFUND NUMBER
//////////////////////////////////////////////////

static String
generateRefundNumber(){

return

'RF-'

'${DateTime.now().millisecondsSinceEpoch}';

}

//////////////////////////////////////////////////
// DUPLICATE CHECK
//////////////////////////////////////////////////

static Future<bool>
isDuplicateRefund(
String saleId,
) async {

final refunds=

await getRefunds();

return refunds.any(

(refund)=>

refund.saleId
==
saleId,

);

}

//////////////////////////////////////////////////
// PROCESS
//////////////////////////////////////////////////

static Future<RefundModel>
processRefund({

required SaleModel sale,

required String cashierId,

required String cashierName,

required String cashierRole,

required double refundAmount,

required String reason,

required List<Map<String,dynamic>>
refundedItems,

bool approved=false,

String approvedBy='',

}) async {

//////////////////////////////////////////////////
// VALIDATION
//////////////////////////////////////////////////

if(
sale.isRefunded
){

throw Exception(
'Sale already refunded',
);

}

if(
refundAmount<=0
){

throw Exception(
'Invalid refund amount',
);

}

if(
refundAmount>
sale.total
){

throw Exception(
'Refund exceeds total',
);

}

if(

cashierRole
.toLowerCase()

==

'cashier'

&&

!approved

){

throw Exception(
'Manager approval required',
);

}

if(
await isDuplicateRefund(
sale.id,
)
){

throw Exception(
'Duplicate refund blocked',
);

}

try{

//////////////////////////////////////////////////
// RESTORE STOCK
//////////////////////////////////////////////////

for (final item in refundedItems) {

  final map = Map<String, dynamic>.from(item);

  //////////////////////////////////////////////////
  // SUPPORT BOTH DATA STRUCTURES
  //////////////////////////////////////////////////

  String productId =
      map['productId']?.toString() ?? '';

  if (productId.isEmpty &&
      map['product'] is Map) {

    productId =
        Map<String, dynamic>.from(
          map['product'],
        )['id']?.toString() ?? '';

    // Make restoreStockFromMap() happy
    map['productId'] = productId;
  }

  if (productId.isEmpty) {
    continue;
  }

  await InventoryTransactionService
      .restoreStockFromMap(map);
}

//////////////////////////////////////////////////
// CREATE
//////////////////////////////////////////////////

final refund=

RefundModel(

id:
_uuid.v4(),

refundNumber:
generateRefundNumber(),

saleId:
sale.id,

receiptNumber:
sale.receiptNumber,

cashierId:
cashierId,

cashierName:
cashierName,

customerName:
sale.customerName,

refundAmount:
refundAmount,

reason:
reason,

status:
RefundStatus.completed,

refundedItems:
refundedItems,

approved:
approved,

approvedBy:
approvedBy,

transactionId:'',

recoveryId:'',

recoveryRequired:false,

inventoryRestored:true,

auditLogged:true,

retryCount:0,

lastError:'',

metadata:{

'saleTotal':
sale.total,

'cashierRole':
cashierRole,

},

createdAt:
DateTime.now(),

updatedAt:
DateTime.now(),

completedAt:
DateTime.now(),

);

//////////////////////////////////////////////////
// SAVE
//////////////////////////////////////////////////

final box=
await openBox();

await box.put(
refund.id,
refund.toMap(),
);

if(
box.length % 20 == 0
){

await box.flush();

}
//////////////////////////////////////////////////
// UPDATE SALE
//////////////////////////////////////////////////

if (refundAmount >= sale.total) {

  //////////////////////////////////////////////////
  // FULL REFUND
  //////////////////////////////////////////////////

  await SalesService.markSaleRefunded(
    saleId: sale.id,
    refundedAmount: refundAmount,
    refundReference: refund.id,
  );

} else {

  //////////////////////////////////////////////////
  // PARTIAL REFUND
  //////////////////////////////////////////////////

  await SalesService.markSalePartiallyRefunded(
    saleId: sale.id,
    refundedAmount: refundAmount,
    refundReference: refund.id,
  );

}

//////////////////////////////////////////////////
// REVERSE CUSTOMER CREDIT
//////////////////////////////////////////////////

if (sale.isCreditSale &&
    sale.customerId.trim().isNotEmpty &&
    refundAmount > 0 &&
    sale.balance > 0) {

  //////////////////////////////////////////////////
  // NEVER REVERSE MORE THAN THE
  // CUSTOMER STILL OWES
  //////////////////////////////////////////////////

  final double amountToReverse =
      refundAmount > sale.balance
          ? sale.balance
          : refundAmount;

  await CustomerService.reverseCreditDebt(
    customerId: sale.customerId,
    amount: amountToReverse,
  );
}

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

await AuditLogService
.logRefund(

refundId:
refund.id,

userId:
cashierId,

);

//////////////////////////////////////////////////
// MESSAGE
//////////////////////////////////////////////////

try{

if(
sale.customerPhone
.trim()
.isNotEmpty
){

await ReceiptShareService
.shareMessage(

phone:
sale.customerPhone,

message:

'Refund processed\n'

'Receipt: ${sale.receiptNumber}\n'

'Amount: ${refund.refundAmount}',

);

}

}catch(_){}

return refund;

}catch(e){

debugPrint(
'[REFUND ERROR] $e',
);

rethrow;

}

}

//////////////////////////////////////////////////
// GET
//////////////////////////////////////////////////

static Future<List<RefundModel>>
getRefunds()
async{

final box=
await openBox();

final refunds=

box.values.map(

(e)=>

RefundModel.fromMap(

Map<dynamic,dynamic>.from(
e,
),

),

).toList();

refunds.sort(

(a,b)=>

b.createdAt.compareTo(
a.createdAt,
),

);

return refunds;

}

//////////////////////////////////////////////////
// TOTAL
//////////////////////////////////////////////////

static Future<double>
getTotalRefundAmount()
async{

final refunds=

await getRefunds();

double total=0;

for(
final refund
in refunds
){

if(
refund.status
!=
RefundStatus.completed
){
continue;
}

total+=
refund.refundAmount;

}

return total;

}

}