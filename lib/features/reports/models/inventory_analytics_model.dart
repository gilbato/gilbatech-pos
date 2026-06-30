class InventoryAnalyticsModel {
  final int totalProducts;

  final int lowStockProducts;

  final int outOfStockProducts;

  final double inventoryValue;

  final double stockHealthScore;

  const InventoryAnalyticsModel({
    required this.totalProducts,
    required this.lowStockProducts,
    required this.outOfStockProducts,
    required this.inventoryValue,
    required this.stockHealthScore,
  });
}