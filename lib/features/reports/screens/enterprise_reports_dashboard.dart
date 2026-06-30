import 'package:flutter/material.dart';
import '../models/report_period.dart';
import '../services/profitability_service.dart';
import '../models/customer_intelligence_model.dart';
import '../services/customer_intelligence_service.dart';
import '../widgets/customer_intelligence_card.dart';

import '../widgets/executive_insights_card.dart';
import '../widgets/recommendations_card.dart';
import '../models/refund_analytics_model.dart';
import '../services/refund_report_service.dart';
import '../widgets/refund_analytics_card.dart';

import '../models/daily_business_statement_model.dart';
import '../models/executive_kpi_model.dart';
import '../models/top_product_model.dart';
import '../models/profitability_model.dart';

import '../services/daily_business_statement_service.dart';
import '../services/executive_kpi_service.dart';
import '../services/top_products_service.dart';
import '../services/executive_report_service.dart';

import '../widgets/business_health_card.dart';

import '../models/business_health_model.dart';
import '../models/executive_insight_model.dart';
import '../models/recommendation_model.dart';

import '../services/business_health_service.dart';
import '../services/insights_engine_service.dart';
import '../services/recommendation_service.dart';



import '../widgets/daily_statement_card.dart';
import '../widgets/executive_kpi_grid.dart';
import '../widgets/executive_summary_card.dart';
import '../widgets/financial_position_card.dart';
import '../widgets/top_products_card.dart';
import '../widgets/quick_reports_grid.dart';
import '../models/sales_trend_model.dart';
import '../services/sales_trend_service.dart';
import '../widgets/sales_trend_card.dart';
import '../models/inventory_analytics_model.dart';
import '../services/inventory_analytics_service.dart';
import '../widgets/inventory_analytics_card.dart';
import '../widgets/report_period_selector.dart';

import '../widgets/profitability_card.dart';

class EnterpriseReportsDashboard
extends StatefulWidget {
const EnterpriseReportsDashboard({
super.key,
});

@override
State<EnterpriseReportsDashboard>
createState() =>
_EnterpriseReportsDashboardState();
}

class _EnterpriseReportsDashboardState
extends 
State<
EnterpriseReportsDashboard> {
bool loading = true;

DailyBusinessStatementModel?
report;

ExecutiveKpiModel?
kpi;

List<TopProductModel>
topProducts = [];

List<SalesTrendModel>
    salesTrend = [];
    
InventoryAnalyticsModel?
    inventoryAnalytics;

ProfitabilityModel?
    profitability;

CustomerIntelligenceModel?
    customerIntelligence;

RefundAnalyticsModel?
    refundAnalytics;

ReportPeriod selectedPeriod =
    ReportPeriod.today; 
 BusinessHealthModel?
    businessHealth;

List<ExecutiveInsightModel>
    executiveInsights = [];

List<RecommendationModel>
    recommendations = [];    

@override
void initState() {
super.initState();
load();
}

//////////////////////////////////////////////////
// LOAD DASHBOARD
//////////////////////////////////////////////////

Future<void> load() async {
  setState(() {
    loading = true;
  });

  try {
final results =
    await Future.wait([
  DailyBusinessStatementService.generate(
    period: selectedPeriod,
  ),
  ExecutiveKpiService.generate(
    period: selectedPeriod,
  ),
  TopProductsService.getTopProducts(
  period: selectedPeriod,
),

  SalesTrendService.getTrend(
    period: selectedPeriod,
  ),
  InventoryAnalyticsService.generate(),
  ProfitabilityService.generate(
  period: selectedPeriod,
),
   
  CustomerIntelligenceService.generate(
  period: selectedPeriod,
),

RefundReportService.generate(
  period: selectedPeriod,
),
 

]);

  final dashboardReport =
      results[0]
          as DailyBusinessStatementModel;

  final dashboardKpi =
      results[1]
          as ExecutiveKpiModel;

  final products =
      results[2]
          as List<TopProductModel>;
  final trend =
    results[3]
        as List<SalesTrendModel>;

final inventory =
    results[4]
        as InventoryAnalyticsModel;

final profitabilityData =
    results[5]
        as ProfitabilityModel; 
final customerData =
    results[6]
        as CustomerIntelligenceModel;

final refundData =
    results[7]
        as RefundAnalyticsModel;

final profitMargin =
    dashboardReport.netSales > 0
        ? (dashboardReport.totalProfit /
                dashboardReport.netSales) *
            100
        : 0.0;

final health =
    BusinessHealthService.generate(
  profitMargin: profitMargin,
  collectionRate:
      customerData.collectionRate,
  inventoryScore:
      inventory.stockHealthScore,
);

final insights =
    InsightsEngineService.generate(
  profitability:
      profitabilityData,
  customer:
      customerData,
  inventory:
      inventory,
);

final recs =
    RecommendationService.generate(
  profitability:
      profitabilityData,
  customer:
      customerData,
  inventory:
      inventory,
);

  if (!mounted) {
    return;
  }

  setState(() {
  report = dashboardReport;

  kpi = dashboardKpi;

  topProducts = products;

  salesTrend = trend;

  inventoryAnalytics = inventory;

  profitability = profitabilityData;

  customerIntelligence = customerData;

  refundAnalytics =
    refundData;

  businessHealth = health;

  executiveInsights = insights;

  recommendations = recs;


  loading = false;
});

} catch (e) {
  if (!mounted) {
    return;
  }

  setState(() {
    loading = false;
  });
}


}

@override
Widget build(
BuildContext context,
) {
if (loading) {
return const Scaffold(
body: Center(
child:
CircularProgressIndicator(),
),
);
}

if (report == null) {
  return Scaffold(
    appBar: AppBar(
      title: const Text(
        'Executive Dashboard',
      ),
    ),
    body: const Center(
      child: Text(
        'No report data available',
      ),
    ),
  );
}

final data = report!;

return Scaffold(
appBar: AppBar(
title: const Text(
'Executive Dashboard',
),


actions: [

  //////////////////////////////////////////////////
  // PDF EXPORT
  //////////////////////////////////////////////////

  IconButton(
    tooltip:
        'Export PDF',

    icon: const Icon(
      Icons.picture_as_pdf,
    ),

    onPressed: () async {

      try {

        await ExecutiveReportService
    .exportExecutivePdf(
  period: selectedPeriod,
);

      } catch (e) {

        if (!context.mounted) {
          return;
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(

          SnackBar(
            content: Text(
              'PDF Export Failed: $e',
            ),
          ),

        );

      }

    },
  ),

  //////////////////////////////////////////////////
  // EXCEL EXPORT
  //////////////////////////////////////////////////

  IconButton(
    tooltip:
        'Export Excel',

    icon: const Icon(
      Icons.table_chart,
    ),

    onPressed: () async {

      try {

        await ExecutiveReportService
    .exportExecutiveExcel(
  period: selectedPeriod,
);

      } catch (e) {

        if (!context.mounted) {
          return;
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(

          SnackBar(
            content: Text(
              'Excel Export Failed: $e',
            ),
          ),

        );

      }

    },
  ),
],


),

body: RefreshIndicator(
onRefresh: load,
child: ListView(
padding:
const EdgeInsets.all(
16,
),
children: [

ReportPeriodSelector(
  selected: selectedPeriod,

  onChanged: (period) {

    setState(() {
      selectedPeriod = period;
    });

    load();
  },
),

const SizedBox(
  height: 16,
),
        //////////////////////////////////////////////////
        // KPI GRID
        //////////////////////////////////////////////////

        if (kpi != null)
          ExecutiveKpiGrid(
            sales:
                kpi!.sales,
            profit:
                kpi!.profit,
            orders:
                kpi!.orders,
            customers:
                kpi!.customers,
          ),

        const SizedBox(
          height: 16,
        ),

        //////////////////////////////////////////////////
        // EXECUTIVE SUMMARY
        //////////////////////////////////////////////////

        ExecutiveSummaryCard(
  sales: data.netSales,
  profit: data.totalProfit,
  transactions: data.transactions,
),
      const SizedBox(
  height: 16,
),

SalesTrendCard(
  trend: salesTrend,
),

const SizedBox(
  height: 16,
),


      

        //////////////////////////////////////////////////
        // DAILY STATEMENT
        //////////////////////////////////////////////////

        DailyStatementCard(
          sales:
              data.netSales,
          profit:
              data.totalProfit,
          tax:
              data.totalTax,
          refunds:
              data.totalRefunds,
          discounts:
              data.totalDiscounts,
        ),

        const SizedBox(
          height: 16,
        ),

        //////////////////////////////////////////////////
// FINANCIAL POSITION
//////////////////////////////////////////////////

FinancialPositionCard(
  cash: data.cashSales,
  mobile: data.mobileSales,
  bank: data.bankSales,
  card: data.cardSales,
  credit: data.creditSales,
),

const SizedBox(
  height: 16,
),

//////////////////////////////////////////////////
// PROFITABILITY
//////////////////////////////////////////////////

if (profitability != null)
  ProfitabilityCard(
    data: profitability!,
  ),

const SizedBox(
  height: 16,
),

//////////////////////////////////////////////////
// REFUND INTELLIGENCE
//////////////////////////////////////////////////

if (refundAnalytics != null)
  RefundAnalyticsCard(
    analytics: refundAnalytics!,
  ),

const SizedBox(
  height: 16,
),

        //////////////////////////////////////////////////
        // TOP PRODUCTS
        //////////////////////////////////////////////////

        TopProductsCard(
          products:
              topProducts,
        ),

        const SizedBox(
          height: 16,
        ),

        //////////////////////////////////////////////////
        // CREDIT INTELLIGENCE
        //////////////////////////////////////////////////

        const SizedBox(
  height: 16,
),

if (customerIntelligence != null)
  CustomerIntelligenceCard(
    data:
        customerIntelligence!,
  ),

        const SizedBox(
          height: 16,
        ),

        if (inventoryAnalytics != null)
  InventoryAnalyticsCard(
    analytics:
        inventoryAnalytics!,
  ),

const SizedBox(
  height: 16,
),

       //////////////////////////////////////////////////
// BUSINESS HEALTH
//////////////////////////////////////////////////

if (businessHealth != null)
  BusinessHealthCard(
    profitability:
        businessHealth!
            .profitability,

    inventory:
        businessHealth!
            .inventory,

    collections:
        businessHealth!
            .collections,

    operations:
        businessHealth!
            .overall,
  ),

const SizedBox(
  height: 16,
),

if (executiveInsights.isNotEmpty)
  ExecutiveInsightsCard(
    insights:
        executiveInsights,
  ),

const SizedBox(
  height: 16,
),

if (recommendations.isNotEmpty)
  RecommendationsCard(
    recommendations:
        recommendations,
  ),

const SizedBox(
  height: 16,
),
const SizedBox(
  height: 16,
),

        //////////////////////////////////////////////////
        // REPORT ACTIONS
        //////////////////////////////////////////////////

        const ExecutiveActionsGrid(),

        const SizedBox(
          height: 40,
        ),
      ],
    ),
  ),
);


}
}
