class BusinessHealthModel {
  final double profitability;
  final double inventory;
  final double collections;
  final double operations;
  final double overall;

  const BusinessHealthModel({
    required this.profitability,
    required this.inventory,
    required this.collections,
    required this.operations,
    required this.overall,
  });

  String get rating {
    if (overall >= 90) {
      return 'Excellent';
    }

    if (overall >= 80) {
      return 'Very Good';
    }

    if (overall >= 70) {
      return 'Good';
    }

    if (overall >= 60) {
      return 'Fair';
    }

    return 'Needs Attention';
  }
}