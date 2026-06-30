import '../models/report_period.dart';
import '../models/sales_analytics_model.dart';

import 'daily_business_statement_service.dart';

class AnalyticsService {
  AnalyticsService._();

  //////////////////////////////////////////////////
  // GET ANALYTICS
  //////////////////////////////////////////////////

  static Future<SalesAnalyticsModel> getAnalytics({
    ReportPeriod period = ReportPeriod.today,
  }) async {
    final report =
        await DailyBusinessStatementService.generate(
      period: period,
    );

    final averageSale =
        report.transactions > 0
            ? report.netSales / report.transactions
            : 0.0;

    final profitMargin =
        report.netSales > 0
            ? (report.totalProfit / report.netSales) * 100
            : 0.0;

    final collectionRate =
        report.netSales > 0
            ? ((report.netSales - report.creditSales) /
                    report.netSales) *
                100
            : 100.0;

    return SalesAnalyticsModel(
      totalSales: report.netSales,
      totalProfit: report.totalProfit,

      cashSales: report.cashSales,
      mobileSales: report.mobileSales,
      bankSales: report.bankSales,
      creditSales: report.creditSales,

      transactions: report.transactions,
      customers: report.customers,
      productsSold: report.productsSold,

      averageSale: averageSale,
      profitMargin: profitMargin,
      collectionRate: collectionRate,
    );
  }

  //////////////////////////////////////////////////
  // PROFIT MARGIN
  //////////////////////////////////////////////////

  static double profitMargin({
    required double sales,
    required double profit,
  }) {
    if (sales <= 0) {
      return 0;
    }

    return (profit / sales) * 100;
  }

  //////////////////////////////////////////////////
  // COLLECTION RATE
  //////////////////////////////////////////////////

  static double collectionRate({
    required double sales,
    required double credit,
  }) {
    if (sales <= 0) {
      return 100;
    }

    return ((sales - credit) / sales) * 100;
  }
}
