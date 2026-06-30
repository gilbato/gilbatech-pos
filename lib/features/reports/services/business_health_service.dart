import '../models/business_health_model.dart';

class BusinessHealthService {
  BusinessHealthService._();

  static BusinessHealthModel generate({
    required double profitMargin,
    required double collectionRate,
    required double inventoryScore,
  }) {

    final profitability =
        _profitabilityScore(
      profitMargin,
    );

    final collections =
        collectionRate;

    final inventory =
        inventoryScore;

    final operations =
        (profitability +
                collections +
                inventory) /
            3;

    final overall =
        (profitability +
                collections +
                inventory +
                operations) /
            4;

    return BusinessHealthModel(
      profitability:
          profitability,
      inventory:
          inventory,
      collections:
          collections,
      operations:
          operations,
      overall:
          overall,
    );
  }

  static double _profitabilityScore(
    double margin,
  ) {
    if (margin >= 30) {
      return 100;
    }

    if (margin >= 20) {
      return 85;
    }

    if (margin >= 10) {
      return 70;
    }

    if (margin >= 5) {
      return 60;
    }

    return 40;
  }
}