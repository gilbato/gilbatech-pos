import '../models/executive_kpi_model.dart';
import '../models/report_period.dart';

import 'analytics_service.dart';

class ExecutiveKpiService {
  ExecutiveKpiService._();

  //////////////////////////////////////////////////
  // GENERATE KPI
  //////////////////////////////////////////////////

  static Future<ExecutiveKpiModel> generate({
    ReportPeriod period = ReportPeriod.today,
  }) async {
    final analytics =
        await AnalyticsService.getAnalytics(
      period: period,
    );

    return ExecutiveKpiModel(
      sales: analytics.totalSales,
      profit: analytics.totalProfit,
      orders: analytics.transactions,
      customers: analytics.customers,
    );
  }

  //////////////////////////////////////////////////
  // KPI SCORE
  //////////////////////////////////////////////////

  static double calculateScore({
    required double sales,
    required double profit,
  }) {
    if (sales <= 0) {
      return 0;
    }

    return ((profit / sales) * 100)
        .clamp(0.0, 100.0);
  }

  //////////////////////////////////////////////////
  // BUSINESS STATUS
  //////////////////////////////////////////////////

  static String getStatus({
    required double margin,
  }) {
    if (margin >= 30) {
      return 'Excellent';
    }

    if (margin >= 20) {
      return 'Good';
    }

    if (margin >= 10) {
      return 'Fair';
    }

    return 'Needs Attention';
  }

  //////////////////////////////////////////////////
  // KPI HEALTH
  //////////////////////////////////////////////////

  static bool isHealthy({
    required double sales,
    required double profit,
  }) {
    return calculateScore(
          sales: sales,
          profit: profit,
        ) >=
        20;
  }

  //////////////////////////////////////////////////
  // KPI COLOR INDEX
  //////////////////////////////////////////////////

  static int healthIndex({
    required double margin,
  }) {
    if (margin >= 30) {
      return 3; // Excellent
    }

    if (margin >= 20) {
      return 2; // Good
    }

    if (margin >= 10) {
      return 1; // Fair
    }

    return 0; // Needs Attention
  }
}