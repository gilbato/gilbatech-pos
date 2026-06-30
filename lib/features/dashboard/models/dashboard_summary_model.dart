import 'package:intl/intl.dart';

import '../../audit_logs/models/audit_log_model.dart';
import '../../sales/models/credit_alert_model.dart';

enum DashboardHealth {
  excellent,
  warning,
  critical,
}

class DashboardSummaryModel {

//////////////////////////////////////////////////
// BUSINESS
//////////////////////////////////////////////////

final String shopName;
final String ownerName;
final String logoPath;
final String currencySymbol;

//////////////////////////////////////////////////
// LICENSE
//////////////////////////////////////////////////

final String licenseType;
final String licenseStatus;
final String licenseExpiry;

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

final double todaySales;
final double todayProfit;
final double weeklySales;
final double monthlySales;
final double salesGrowth;

final double creditSales;
final double todayOutstandingCredit;

final int todaySalesCount;
final int heldSalesCount;

//////////////////////////////////////////////////
// SALES ANALYTICS
//////////////////////////////////////////////////

final double taxCollected;

final double discountsGiven;

final int refundedSales;

final int voidedSales;

final int managerApprovals;

final int itemsSold;

//////////////////////////////////////////////////
// INVENTORY
//////////////////////////////////////////////////

final int totalProducts;
final int lowStockCount;
final int outOfStockCount;

//////////////////////////////////////////////////
// CUSTOMERS
//////////////////////////////////////////////////

final int totalCustomers;
final int blockedCustomers;
final int highRiskCustomers;

//////////////////////////////////////////////////
// CREDIT
//////////////////////////////////////////////////

final double totalCreditSales;
final double outstandingCredit;
final double overdueCredit;
final double highRiskCredit;

final int pendingCreditSales;
final int blockedCustomerSales;
final int pendingManagerApprovals;

//////////////////////////////////////////////////
// PAYMENTS
//////////////////////////////////////////////////

final double todayCash;
final double todayMobile;
final double todayBank;
final double todayCard;

//////////////////////////////////////////////////
// TRANSACTIONS
//////////////////////////////////////////////////

final int todayTransactions;
final int completedTransactions;
final int pendingTransactions;
final int failedTransactions;

//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

final String topProduct;
final int topProductSales;

//////////////////////////////////////////////////
// NOTIFICATIONS
//////////////////////////////////////////////////

final int notifications;
final List<CreditAlertModel> alerts;

//////////////////////////////////////////////////
// USER ROLE
//////////////////////////////////////////////////

final bool isOwner;
final bool isManager;
final bool isCashier;

//////////////////////////////////////////////////
// ACTIVITY
//////////////////////////////////////////////////

final List<AuditLogModel>
recentLogs;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const DashboardSummaryModel({

required this.shopName,
required this.ownerName,
required this.logoPath,
required this.currencySymbol,

required this.licenseType,
required this.licenseStatus,
required this.licenseExpiry,

required this.todaySales,
required this.todayProfit,
required this.weeklySales,
required this.monthlySales,
required this.salesGrowth,

required this.creditSales,
required this.todayOutstandingCredit,

required this.todaySalesCount,
required this.heldSalesCount,

required this.taxCollected,
required this.discountsGiven,

required this.refundedSales,
required this.voidedSales,

required this.managerApprovals,

required this.itemsSold,

required this.totalProducts,
required this.lowStockCount,
required this.outOfStockCount,

required this.totalCustomers,
required this.blockedCustomers,
required this.highRiskCustomers,

required this.totalCreditSales,
required this.outstandingCredit,
required this.overdueCredit,
required this.highRiskCredit,

required this.pendingCreditSales,
required this.blockedCustomerSales,
required this.pendingManagerApprovals,

required this.todayCash,
required this.todayMobile,
required this.todayBank,
required this.todayCard,

required this.todayTransactions,
required this.completedTransactions,
required this.pendingTransactions,
required this.failedTransactions,

required this.topProduct,
required this.topProductSales,

required this.notifications,
required this.alerts,

required this.isOwner,
required this.isManager,
required this.isCashier,

required this.recentLogs,

});

//////////////////////////////////////////////////
// MONEY
//////////////////////////////////////////////////

String money(
double amount,
){

return

"$currencySymbol "
"${NumberFormat('#,##0.00').format(amount)}";

}

//////////////////////////////////////////////////
// FORMATTED
//////////////////////////////////////////////////

String get formattedTodaySales =>
money(todaySales);

String get formattedTodayProfit =>
money(todayProfit);

String get formattedCreditSales =>
money(creditSales);

String get formattedOutstanding =>
money(outstandingCredit);
String get formattedCash =>
money(todayCash);

String get formattedMobile =>
money(todayMobile);

String get formattedBank =>
money(todayBank);

String get formattedCard =>
money(todayCard);

String get formattedOutstandingCredit =>
money(outstandingCredit);

//////////////////////////////////////////////////
// TOTAL PAYMENTS
//////////////////////////////////////////////////

double get paymentTotal{

return

todayCash+
todayMobile+
todayBank+
todayCard;

}

//////////////////////////////////////////////////
// STATUS
//////////////////////////////////////////////////

bool get hasLowStock =>
lowStockCount>0;

bool get hasCreditRisk =>

overdueCredit>0||

highRiskCredit>0;

bool get hasAlerts =>

alerts.isNotEmpty;

//////////////////////////////////////////////////
// HEALTH
//////////////////////////////////////////////////

DashboardHealth get health{

if(

failedTransactions>5||

overdueCredit>10000||

highRiskCredit>5000

){

return DashboardHealth.critical;

}

if(

lowStockCount>5||

pendingTransactions>5

){

return DashboardHealth.warning;

}

return DashboardHealth.excellent;

}

//////////////////////////////////////////////////
// EMPTY
//////////////////////////////////////////////////

factory DashboardSummaryModel.empty(){

return const DashboardSummaryModel(

shopName:'Gilbatech POS',
ownerName:'Staff',
logoPath:'',
currencySymbol:'TSh',

licenseType:'Professional',
licenseStatus:'Active',
licenseExpiry:'--',

todaySales:0,
todayProfit:0,
weeklySales:0,
monthlySales:0,
salesGrowth:0,

creditSales:0,
todayOutstandingCredit:0,

todaySalesCount:0,
heldSalesCount:0,

taxCollected:0,
discountsGiven:0,

refundedSales:0,
voidedSales:0,

managerApprovals:0,

itemsSold:0,

totalProducts:0,
lowStockCount:0,
outOfStockCount:0,

totalCustomers:0,
blockedCustomers:0,
highRiskCustomers:0,

totalCreditSales:0,
outstandingCredit:0,
overdueCredit:0,
highRiskCredit:0,

pendingCreditSales:0,
blockedCustomerSales:0,
pendingManagerApprovals:0,

todayCash:0,
todayMobile:0,
todayBank:0,
todayCard:0,

todayTransactions:0,
completedTransactions:0,
pendingTransactions:0,
failedTransactions:0,

topProduct:'',
topProductSales:0,

notifications:0,
alerts:[],

isOwner:false,
isManager:false,
isCashier:true,

recentLogs:[],

);

}

}