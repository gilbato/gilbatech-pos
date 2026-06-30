class StockValidationService {

  static bool hasEnoughStock({
    required int currentStock,
    required int requestedQty,
  }) {
    return currentStock >= requestedQty;
  }

  static bool canSell({
    required int availableStock,
    required int requestedQuantity,
  }) {
    return hasEnoughStock(
      currentStock: availableStock,
      requestedQty: requestedQuantity,
    );
  }

}