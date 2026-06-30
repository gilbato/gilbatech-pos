import '../models/customer_intelligence_model.dart';
import '../models/inventory_analytics_model.dart';
import '../models/profitability_model.dart';
import '../models/recommendation_model.dart';

class RecommendationService {
  RecommendationService._();

  static List<RecommendationModel>
      generate({
    required ProfitabilityModel profitability,
    required CustomerIntelligenceModel customer,
    required InventoryAnalyticsModel inventory,
  }) {

    final items =
        <RecommendationModel>[];

    if (
        customer.collectionRate <
            90) {
      items.add(
        const RecommendationModel(
          title:
              'Improve Collections',
          description:
              'Increase collection rate above 90%.',
        ),
      );
    }

    if (
        inventory.lowStockProducts >
            0) {
      items.add(
        RecommendationModel(
          title:
              'Restock Inventory',
          description:
              '${inventory.lowStockProducts} products require replenishment.',
        ),
      );
    }

    if (
        profitability.grossMargin <
            10) {
      items.add(
        const RecommendationModel(
          title:
              'Increase Margin',
          description:
              'Review pricing and supplier costs.',
        ),
      );
    }

    return items;
  }
}