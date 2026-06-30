import '../models/profitability_model.dart';
import '../models/report_period.dart';

import 'daily_business_statement_service.dart';

class ProfitabilityService {
  ProfitabilityService._();

  //////////////////////////////////////////////////
  // GENERATE
  //////////////////////////////////////////////////

  static Future<ProfitabilityModel> generate({
    ReportPeriod period = ReportPeriod.today,
  }) async {
    final report =
        await DailyBusinessStatementService.generate(
      period: period,
    );

    final revenue = report.netSales;

    final grossProfit = report.totalProfit;

    final costOfGoods =
        revenue - grossProfit;

    final grossMargin =
        revenue > 0
            ? (grossProfit / revenue) * 100
            : 0.0;

    return ProfitabilityModel(
      revenue: revenue,
      costOfGoods: costOfGoods,
      grossProfit: grossProfit,
      grossMargin: grossMargin,
      netProfit: grossProfit,
    );
  }
}