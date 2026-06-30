import 'package:flutter/foundation.dart';

import '../../sales/models/credit_alert_model.dart';
import '../../sales/services/credit_analytics_service.dart';
import '../../sales/services/customer_blacklist_service.dart';
import '../../sales/services/credit_alert_service.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/dashboard_summary_model.dart';
import '../../sales/models/sale_model.dart';

import '../../auth/models/user_model.dart';
import '../../auth/models/user_role.dart';

import '../../audit_logs/models/audit_log_model.dart';
import '../../audit_logs/services/audit_log_service.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../../customers/services/customer_service.dart';
import '../../products/services/product_service.dart';
import '../../sales/services/sales_service.dart';
import '../../settings/services/settings_service.dart';
import '../../transactions/services/transaction_recovery_service.dart';

class DashboardService {

DashboardService._();

//////////////////////////////////////////////////
// SAFE DOUBLE
//////////////////////////////////////////////////

static double safeDouble(
dynamic value,
){

if(value==null){
return 0;
}

if(value is num){
return value.toDouble();
}

return

double.tryParse(
value.toString(),
)

??

0;

}

//////////////////////////////////////////////////
// SAFE INT
//////////////////////////////////////////////////

static int safeInt(
dynamic value,
){

if(value==null){
return 0;
}

if(value is int){
return value;
}

return

int.tryParse(
value.toString(),
)

??

0;

}

//////////////////////////////////////////////////
// TOP PRODUCT
//////////////////////////////////////////////////

static String getTopProduct(
List sales,
){

final counts=<String,int>{};

for(final sale in sales){

for(final item
in sale.cartItems){

final product=

Map<String,dynamic>.from(

item['product']

??

{},

);

final name=

product['name']
?.toString()

??

'';

if(name.isEmpty){
continue;
}

counts[name]=

(counts[name] ?? 0)

+

safeInt(
item['quantity'],
);

}

}

if(counts.isEmpty){
return '';
}

return counts.entries
.reduce(

(a,b)=>

a.value>b.value

?

a

:

b,

)

.key;

}



//////////////////////////////////////////////////
// LOAD
//////////////////////////////////////////////////

static Future<
DashboardSummaryModel
>

loadDashboardSummary({

UserModel? currentUser,

}) async {

try{

final role=

currentUser?.role

??

UserRole.cashier;

final isOwner=
role==
UserRole.owner;

final isManager=
role==
UserRole.manager;

final isCashier=
role==
UserRole.cashier;

final creditAnalyticsService =
    CreditAnalyticsService();

final blacklistService =
    CustomerBlacklistService();

final alertService =
    CreditAlertService();

//////////////////////////////////////////////////
// LOAD DATA
//////////////////////////////////////////////////

final results =

await Future.wait([

  SettingsService
      .getBusinessSettings(),

  SettingsService
      .getCurrencySettings(),

  ProductService
      .getProducts(),

  ProductService
      .getLowStockProducts(),

  AuditLogService
      .getRecentLogs(
    limit: 10,
  ),

  TransactionRecoveryService
      .getPendingTransactions(),

  TransactionRecoveryService
      .getFailedTransactions(),

  SalesService
      .getSales(),

  SalesService
      .getTodaySalesTotal(),

  SalesService
      .getTodayProfitTotal(),

  SalesService
      .getTodaySalesCount(),

  SalesService
      .getTodayCashTotal(),

  SalesService
      .getTodayMobileTotal(),

  SalesService
      .getTodayBankTotal(),

  SalesService
      .getTodayCardTotal(),

  SalesService
      .getWeeklySalesTotal(),

  SalesService
      .getMonthlySalesTotal(),

  SalesService
      .getCreditSalesTotal(),

  CustomerService
      .getCustomerCount(),

  CustomerService
      .getTotalOutstandingDebt(),

  //////////////////////////////////////////////////
  // CREDIT ANALYTICS
  //////////////////////////////////////////////////

  creditAnalyticsService
      .getTotalOverdue(),

  creditAnalyticsService
      .getHighRiskCustomers(),

  //////////////////////////////////////////////////
  // BLACKLIST
  //////////////////////////////////////////////////

  blacklistService
      .getActiveBlacklists(),

  //////////////////////////////////////////////////
  // ALERTS
  //////////////////////////////////////////////////

  alertService
      .getAlerts(),
]);

//////////////////////////////////////////////////
// MAP
//////////////////////////////////////////////////

final settings=
results[0]
as Map<String,dynamic>;

final currency=
results[1]
as Map<String,dynamic>;

final products=
results[2]
as List;

final lowStock=
results[3]
as List;

final logs=
results[4]
as List<AuditLogModel>;

final pending=
safeInt(results[5]);

final failed=
safeInt(results[6]);

final salesList =
results[7]
as List<SaleModel>;

final sales=
safeDouble(results[8]);

final profit=
safeDouble(results[9]);

final salesCount=
safeInt(results[10]);

final cash=
safeDouble(results[11]);

final mobile=
safeDouble(results[12]);

final bank=
safeDouble(results[13]);

final card=
safeDouble(results[14]);

final weekly=
safeDouble(results[15]);

final monthly=
safeDouble(results[16]);

final creditSales=
safeDouble(results[17]);

final customers=
safeInt(results[18]);

final debt=
safeDouble(results[19]);

//////////////////////////////////////////////////
// CREDIT ANALYTICS
//////////////////////////////////////////////////

final overdueDebt =
    safeDouble(results[20]);

final highRiskCustomers =
    safeInt(results[21]);

//////////////////////////////////////////////////
// BLACKLIST
//////////////////////////////////////////////////

final blacklist =
    results[22] as List;

//////////////////////////////////////////////////
// ALERTS
//////////////////////////////////////////////////

final alerts =
    results[23]
        as List<CreditAlertModel>;

//////////////////////////////////////////////////
// SALES ANALYTICS
//////////////////////////////////////////////////

double taxCollected = 0;
double discountsGiven = 0;

int refundedSales = 0;
int voidedSales = 0;

int managerApprovals = 0;
int itemsSold = 0;

for (final sale in salesList) {

  taxCollected +=
      safeDouble(
        sale.taxAmount,
      );

  discountsGiven +=
      safeDouble(
        sale.discountAmount,
      );

  itemsSold +=
      safeInt(
        sale.totalItems,
      );

  if (sale.isRefunded) {
    refundedSales++;
  }

  if (sale.isVoided) {
    voidedSales++;
  }

  if (sale.managerApproved) {
    managerApprovals++;
  }
}

//////////////////////////////////////////////////
// OUT OF STOCK
//////////////////////////////////////////////////

final outOfStock=

products.where(

(e)=>

safeInt(
e.stock,
)<=0,

).length;

//////////////////////////////////////////////////
// TOP PRODUCT
//////////////////////////////////////////////////

final topProduct=

getTopProduct(
salesList,
);

//////////////////////////////////////////////////
// RETURN
//////////////////////////////////////////////////

return DashboardSummaryModel(

shopName:
settings['shopName']
?? 'Gilbatech POS',

ownerName:
settings['ownerName']
?? 'Staff',

logoPath:
settings['logoPath']
?? '',

currencySymbol:
currency[
'currencySymbol'
]
?? 'TSh',

licenseType:
'Professional',

licenseStatus:
'Active',

licenseExpiry:
'--',

todaySales:
sales,

todayProfit:
profit,

weeklySales:
weekly,

monthlySales:
monthly,

salesGrowth:
0,

creditSales:
creditSales,

todayOutstandingCredit:
debt,

todaySalesCount:
salesCount,

heldSalesCount:
0,

//////////////////////////////////////////////////
// SALES ANALYTICS
//////////////////////////////////////////////////

taxCollected:
    taxCollected,

discountsGiven:
    discountsGiven,

refundedSales:
    refundedSales,

voidedSales:
    voidedSales,

managerApprovals:
    managerApprovals,

itemsSold:
    itemsSold,

totalProducts:
products.length,

lowStockCount:
lowStock.length,

outOfStockCount:
outOfStock,

totalCustomers:
customers,

blockedCustomers:
    blacklist.length,

highRiskCustomers:highRiskCustomers,

totalCreditSales:
creditSales,

outstandingCredit:
debt,

overdueCredit:
    overdueDebt,

highRiskCredit:0,

pendingCreditSales:0,

blockedCustomerSales:0,

pendingManagerApprovals:0,

todayCash:
cash,

todayMobile:
mobile,

todayBank:
bank,

todayCard:
card,

todayTransactions:
salesCount,

completedTransactions:
salesCount,

pendingTransactions:
pending,

failedTransactions:
failed,

topProduct:
topProduct,

topProductSales:0,

notifications:
lowStock.length,

alerts:
    alerts,

isOwner:
isOwner,

isManager:
isManager,

isCashier:
isCashier,

recentLogs:
logs,

);

}catch(e){

debugPrint(
'[Dashboard Error] $e',
);

return DashboardSummaryModel.empty();

}

}

}