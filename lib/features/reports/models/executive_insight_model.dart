enum InsightType {
  positive,
  warning,
  critical,
}

class ExecutiveInsightModel {
  final String message;
  final InsightType type;

  const ExecutiveInsightModel({
    required this.message,
    required this.type,
  });
}