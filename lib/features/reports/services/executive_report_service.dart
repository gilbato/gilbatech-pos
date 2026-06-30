import 'package:intl/intl.dart';

import '../../settings/services/settings_service.dart';

import '../models/report_period.dart';

import '../utils/report_exporter.dart';
import '../services/business_health_service.dart';
import '../services/insights_engine_service.dart';
import '../services/recommendation_service.dart';

import 'daily_business_statement_service.dart';
import 'inventory_analytics_service.dart';
import 'profitability_service.dart';
import 'customer_intelligence_service.dart';
import 'refund_report_service.dart';

class ExecutiveReportService {
ExecutiveReportService._();

//////////////////////////////////////////////////
// EXECUTIVE PDF REPORT
//////////////////////////////////////////////////

static Future<void> exportExecutivePdf({
required ReportPeriod period,
}) async {
//////////////////////////////////////////////////
// BUSINESS SETTINGS
//////////////////////////////////////////////////


final shopName =
    await SettingsService.getValue(
  'shopName',
);

final ownerName =
    await SettingsService.getValue(
  'ownerName',
);

final address =
    await SettingsService.getValue(
  'address',
);

final phone =
    await SettingsService.getValue(
  'phone',
);

final email =
    await SettingsService.getValue(
  'email',
);

//////////////////////////////////////////////////
// REPORT DATA
//////////////////////////////////////////////////

final report =
    await DailyBusinessStatementService
        .generate(
  period: period,
);

final inventory =
    await InventoryAnalyticsService
        .generate();

final profitability =
    await ProfitabilityService
        .generate(
          period: period,
        );

final customerIntelligence =
    await CustomerIntelligenceService
        .generate(
          period: period,
        );

final refundAnalytics =
    await RefundReportService
        .generate(
          period: period,
        );

//////////////////////////////////////////////////
// CALCULATIONS
//////////////////////////////////////////////////

final totalPayments =
    report.cashSales +
    report.mobileSales +
    report.bankSales +
    report.cardSales +
    report.creditSales;

final profitMargin =
    report.netSales > 0
        ? (report.totalProfit /
                report.netSales) *
            100
        : 0.0;

final health =

    BusinessHealthService.generate(

  profitMargin: profitMargin,

  collectionRate:

      customerIntelligence.collectionRate,

  inventoryScore:

      inventory.stockHealthScore,

);



final executiveInsights =

    InsightsEngineService.generate(

  profitability: profitability,

  customer: customerIntelligence,

  inventory: inventory,

);

final recommendations =

    RecommendationService.generate(

  profitability: profitability,

  customer: customerIntelligence,

  inventory: inventory,

);
//////////////////////////////////////////////////
// PERIOD LABEL
//////////////////////////////////////////////////

String periodLabel;

switch (period) {

case ReportPeriod.today:
periodLabel = 'Today';
break;

case ReportPeriod.week:
periodLabel = 'Last 7 Days';
break;

case ReportPeriod.month:
periodLabel = 'This Month';
break;

case ReportPeriod.quarter:
periodLabel = 'Last 3 Months';
break;

case ReportPeriod.sixMonths:
periodLabel = 'Last 6 Months';
break;

case ReportPeriod.year:
periodLabel = 'This Year';
break;

case ReportPeriod.fiveYears:
periodLabel = 'Last 5 Years';
break;

case ReportPeriod.allTime:
periodLabel = 'All Time';
break;

case ReportPeriod.custom:
periodLabel = 'Custom Period';
break;
}

//////////////////////////////////////////////////
// PDF DATA
//////////////////////////////////////////////////

final rows = <List<dynamic>>[
  //////////////////////////////////////////////////
  // HEADER
  //////////////////////////////////////////////////

  [
    'EXECUTIVE BUSINESS REPORT',
    '',
  ],

  [
    'Period',
    periodLabel,
  ],

  [
    'Generated',
    DateFormat(
      'dd MMM yyyy HH:mm',
    ).format(
      DateTime.now(),
    ),
  ],

  ['', ''],

  //////////////////////////////////////////////////
  // BUSINESS PROFILE
  //////////////////////////////////////////////////

  [
    'BUSINESS PROFILE',
    '',
  ],

  [
    'Business Name',
    shopName,
  ],

  [
    'Owner',
    ownerName,
  ],

  [
    'Address',
    address,
  ],

  [
    'Phone',
    phone,
  ],

  [
    'Email',
    email,
  ],

  ['', ''],

  //////////////////////////////////////////////////
  // EXECUTIVE SUMMARY
  //////////////////////////////////////////////////

  [
    'EXECUTIVE SUMMARY',
    '',
  ],

  [
    'Gross Sales',
    report.grossSales,
  ],

  [
    'Net Profit',
    report.totalProfit,
  ],

  [
    'Profit Margin',
    '${profitMargin.toStringAsFixed(2)}%',
  ],

  [
  'Transactions',
  report.transactions.toString(),
],

  ['', ''],

  [
  'EXECUTIVE KPIs',
  '',
],

[
  'Profit Margin',
  '${profitMargin.toStringAsFixed(1)}%',
],

[
  'Collection Rate',
  '${customerIntelligence.collectionRate.toStringAsFixed(1)}%',
],

[
  'Inventory Health',
  '${inventory.stockHealthScore.toStringAsFixed(0)}%',
],

[
  'Total Customers',
  customerIntelligence.totalCustomers.toString(),
],

  //////////////////////////////////////////////////
  // FINANCIAL POSITION
  //////////////////////////////////////////////////

  [
    'FINANCIAL POSITION',
    '',
  ],

  [
    'Cash Sales',
    report.cashSales,
  ],

  [
    'Mobile Money',
    report.mobileSales,
  ],

  [
    'Bank Sales',
    report.bankSales,
  ],

  [
    'Card Sales',
    report.cardSales,
  ],

  [
    'Credit Sales',
    report.creditSales,
  ],

  [
    'Total Collections',
    totalPayments,
  ],

  ['', ''],

  //////////////////////////////////////////////////
  // PROFITABILITY
  //////////////////////////////////////////////////

  [
    'PROFITABILITY ANALYSIS',
    '',
  ],

[
  'REFUND ANALYTICS',
  '',
],

[
  'Refund Amount',
  refundAnalytics.refundAmount,
],

[
  'Refund Count',
  refundAnalytics.refundCount.toString(),
],

[
  'Refund Rate',
  '${refundAnalytics.refundRate.toStringAsFixed(1)}%',
],

[
  'Top Reason',
  refundAnalytics.topReason,
],

[
  'Top Product',
  refundAnalytics.topProduct,
],

[
  '',
  '',
],


  [
    'Revenue',
    profitability.revenue,
  ],

  [
    'Cost Of Goods',
    profitability.costOfGoods,
  ],

  [
    'Gross Profit',
    profitability.grossProfit,
  ],

  [
    'Gross Margin',
    '${profitability.grossMargin.toStringAsFixed(1)}%',
  ],

  [
    'Net Profit',
    profitability.netProfit,
  ],

  ['', ''],

  //////////////////////////////////////////////////
  // CUSTOMER INTELLIGENCE
  //////////////////////////////////////////////////

  [
    'CUSTOMER INTELLIGENCE',
    '',
  ],

  [
    'Top Customer',
    customerIntelligence.topCustomer,
  ],

  [
    'Top Customer Spend',
    customerIntelligence.topCustomerSpend,
  ],

  [
    'Highest Debtor',
    customerIntelligence.highestDebtor,
  ],

  [
    'Outstanding Debt',
    customerIntelligence.highestDebt,
  ],

  [
    'Collection Rate',
    '${customerIntelligence.collectionRate.toStringAsFixed(1)}%',
  ],

  ['', ''],

 
  //////////////////////////////////////////////////
  // INVENTORY INTELLIGENCE
  //////////////////////////////////////////////////

  [
    'INVENTORY INTELLIGENCE',
    '',
  ],

  [
    'Inventory Value',
    inventory.inventoryValue,
  ],

  [
  'Total Products',
  inventory.totalProducts.toString(),
],

[
  'Low Stock Products',
  inventory.lowStockProducts.toString(),
],

[
  'Out Of Stock',
  inventory.outOfStockProducts.toString(),
],
  

  [
    'Health Score',
    '${inventory.stockHealthScore.toStringAsFixed(0)}%',
  ],

  ['', ''],

 

[
  'BUSINESS HEALTH',
  '',
],

[
  'Overall Score',
  '${health.overall.toStringAsFixed(1)}%',
],

[
  'Rating',
  health.rating,
],

[
  'Profitability Score',
  '${health.profitability.toStringAsFixed(1)}%',
],

[
  'Collection Score',
  '${health.collections.toStringAsFixed(1)}%',
],

[
  'Inventory Score',
  '${health.inventory.toStringAsFixed(1)}%',
],

  //////////////////////////////////////////////////
  // MANAGEMENT INSIGHTS
  //////////////////////////////////////////////////

[
  'EXECUTIVE INSIGHTS',
  '',
],

for (final insight
    in executiveInsights)
  [
    insight.type.name.toUpperCase(),
    insight.message,
  ],

[
  '',
  '',
],

[
  'RECOMMENDATIONS',
  '',
],

for (final recommendation
    in recommendations)
  [
    recommendation.title,
    recommendation.description,
  ],
];

await ReportExporter
    .exportPdfAndOpen(
  title:
      '$shopName Executive Report',
  rows: rows,
);


}

//////////////////////////////////////////////////
// EXECUTIVE EXCEL REPORT
//////////////////////////////////////////////////

static Future<void>
exportExecutiveExcel({
required ReportPeriod period,
}) async {
final report =
await DailyBusinessStatementService
.generate(
period: period,
);


final rows = [
  ['Metric', 'Value'],

  ['Sales', report.grossSales],

  ['Profit', report.totalProfit],

  ['Transactions', report.transactions],

  ['Cash Sales', report.cashSales],

  ['Mobile Sales', report.mobileSales],

  ['Bank Sales', report.bankSales],

  ['Card Sales', report.cardSales],

  ['Credit Sales', report.creditSales],
];

await ReportExporter
    .exportExcelAndOpen(
  sheetName:
      'Executive Report',
  rows: rows,
);


}
}
