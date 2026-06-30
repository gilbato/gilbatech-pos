import '../models/customer_intelligence_model.dart';
import '../models/executive_insight_model.dart';
import '../models/inventory_analytics_model.dart';
import '../models/profitability_model.dart';

class InsightsEngineService {
  InsightsEngineService._();

  static List<ExecutiveInsightModel>
      generate({
    required ProfitabilityModel profitability,
    required CustomerIntelligenceModel customer,
    required InventoryAnalyticsModel inventory,
  }) {

    final insights =
        <ExecutiveInsightModel>[];

    if (
        profitability.netProfit >
            0) {
      insights.add(
        const ExecutiveInsightModel(
          message:
              'Business is operating profitably.',
          type:
              InsightType.positive,
        ),
      );
    }

    if (
        inventory.stockHealthScore >=
            90) {
      insights.add(
        const ExecutiveInsightModel(
          message:
              'Inventory health is excellent.',
          type:
              InsightType.positive,
        ),
      );
    }

    if (
        customer.collectionRate <
            80) {
      insights.add(
        const ExecutiveInsightModel(
          message:
              'Collection rate requires improvement.',
          type:
              InsightType.warning,
        ),
      );
    }

    if (
        customer.highestDebt >
            0) {
      insights.add(
        ExecutiveInsightModel(
          message:
              '${customer.highestDebtor} has outstanding debt.',
          type:
              InsightType.warning,
        ),
      );
    }

    return insights;
  }
}