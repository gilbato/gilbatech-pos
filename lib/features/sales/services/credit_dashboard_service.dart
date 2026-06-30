import '../models/credit_dashboard_metric_model.dart';

import 'collection_performance_service.dart';
import 'credit_analytics_service.dart';

class CreditDashboardService {

  final CreditAnalyticsService
      _analytics =
      CreditAnalyticsService();

  final CollectionPerformanceService
      _collections =
      CollectionPerformanceService();

  Future<CreditDashboardMetricModel>
      loadDashboard()
  async {

    final outstanding =
        await _analytics
            .getTotalOutstanding();

    final overdue =
        await _analytics
            .getTotalOverdue();

    final customers =
        await _analytics
            .getCustomersWithDebt();

    final loans =
        await _analytics
            .getActiveLoans();

    final collections =
        await _collections
            .generateReport();

    return CreditDashboardMetricModel(

      outstanding:
          outstanding,

      overdue:
          overdue,

      collectedToday:
          collections
              .todayCollections,

      collectedMonth:
          collections
              .monthCollections,

      customersWithDebt:
          customers,

      activeLoans:
          loans,
    );
  }
}