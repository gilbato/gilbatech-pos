import '../../products/models/product_model.dart';
import '../../products/services/product_service.dart';

import '../models/inventory_analytics_model.dart';

class InventoryAnalyticsService {
  InventoryAnalyticsService._();

  static Future<InventoryAnalyticsModel>
      generate() async {
    final List<ProductModel>
        products =
        await ProductService
            .getProducts();

    int lowStock = 0;

    int outOfStock = 0;

    double inventoryValue = 0;

    for (final product in products) {
      if (product.stock <= 0) {
        outOfStock++;
      }

      if (product.stock > 0 &&
          product.stock <= 5) {
        lowStock++;
      }

      inventoryValue +=
          product.stock *
              product.sellingPrice;
    }

    final totalProducts =
        products.length;

    double healthScore = 100;

    if (totalProducts > 0) {
      healthScore =
          ((totalProducts -
                      lowStock -
                      outOfStock) /
                  totalProducts) *
              100;
    }

    return InventoryAnalyticsModel(
      totalProducts:
          totalProducts,

      lowStockProducts:
          lowStock,

      outOfStockProducts:
          outOfStock,

      inventoryValue:
          inventoryValue,

      stockHealthScore:
          healthScore,
    );
  }
}