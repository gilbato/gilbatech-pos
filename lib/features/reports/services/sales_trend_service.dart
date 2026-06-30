import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_transaction_service.dart';

import '../models/report_period.dart';
import '../models/sales_trend_model.dart';

class SalesTrendService {
SalesTrendService._();

//////////////////////////////////////////////////
// GET TREND
//////////////////////////////////////////////////

static Future<List<SalesTrendModel>> getTrend({
  ReportPeriod period = ReportPeriod.week,
}) async {
  final sales =
      await SalesTransactionService.getTransactions();

  switch (period) {
    case ReportPeriod.today:
      return _todayTrend(sales);

    case ReportPeriod.week:
      return _weeklyTrend(sales);

    case ReportPeriod.month:
      return _monthlyTrend(sales);

    case ReportPeriod.quarter:
    case ReportPeriod.sixMonths:
    case ReportPeriod.year:
    case ReportPeriod.fiveYears:
    case ReportPeriod.allTime:
    case ReportPeriod.custom:
      return _yearlyTrend(sales);
  }
}
//////////////////////////////////////////////////
// TODAY (HOURLY SALES)
//////////////////////////////////////////////////

static List<SalesTrendModel> _todayTrend(
  List<SaleModel> sales,
) {
  final now = DateTime.now();

  final Map<String, double> totals = {};

  for (final sale in sales) {
    if (sale.isVoided || sale.isRefunded) {
      continue;
    }

    if (sale.createdAt.year != now.year ||
        sale.createdAt.month != now.month ||
        sale.createdAt.day != now.day) {
      continue;
    }

    final hour = sale.createdAt.hour;

    final label =
        '${hour.toString().padLeft(2, '0')}:00';

    totals.update(
      label,
      (value) => value + sale.total,
      ifAbsent: () => sale.total,
    );
  }

  final entries = totals.entries.toList()
    ..sort(
      (a, b) => a.key.compareTo(b.key),
    );

  return entries
      .map(
        (entry) => SalesTrendModel(
          label: entry.key,
          sales: entry.value,
        ),
      )
      .toList();
}

//////////////////////////////////////////////////
// WEEK (7 DAYS)
//////////////////////////////////////////////////

static List<SalesTrendModel>
_weeklyTrend(
List<SaleModel> sales,
) {


final Map<String, double>
    totals = {
  'Mon': 0,
  'Tue': 0,
  'Wed': 0,
  'Thu': 0,
  'Fri': 0,
  'Sat': 0,
  'Sun': 0,
};

final weekAgo =
    DateTime.now().subtract(
  const Duration(
    days: 7,
  ),
);

for (final sale in sales) {

  if (sale.isVoided || sale.isRefunded) {
  continue;
}

  if (!sale.createdAt
      .isAfter(
    weekAgo,
  )) {
    continue;
  }

  const labels = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  final day =
      labels[sale.createdAt.weekday]!;

  totals[day] =
      (totals[day] ?? 0) +
          sale.total;
}

return totals.entries
    .map(
      (e) => SalesTrendModel(
        label: e.key,
        sales: e.value,
      ),
    )
    .toList();


}

//////////////////////////////////////////////////
// MONTH (WEEKS)
//////////////////////////////////////////////////

static List<SalesTrendModel>
_monthlyTrend(
List<SaleModel> sales,
) {


final now = DateTime.now();

final Map<String, double>
    totals = {
  'W1': 0,
  'W2': 0,
  'W3': 0,
  'W4': 0,
  'W5': 0,
};

for (final sale in sales) {

  if (sale.isVoided || sale.isRefunded) {
  continue;
}

  if (sale.createdAt.year !=
          now.year ||
      sale.createdAt.month !=
          now.month) {
    continue;
  }

  final week =
      ((sale.createdAt.day - 1) ~/ 7) + 1;

  final key =
      'W$week';

  totals[key] =
      (totals[key] ?? 0) +
          sale.total;
}

return totals.entries
    .map(
      (e) => SalesTrendModel(
        label: e.key,
        sales: e.value,
      ),
    )
    .toList();


}

//////////////////////////////////////////////////
// YEARLY TREND
//////////////////////////////////////////////////

static List<SalesTrendModel>
_yearlyTrend(
List<SaleModel> sales,
) {


final Map<String, double>
    totals = {
  'Jan': 0,
  'Feb': 0,
  'Mar': 0,
  'Apr': 0,
  'May': 0,
  'Jun': 0,
  'Jul': 0,
  'Aug': 0,
  'Sep': 0,
  'Oct': 0,
  'Nov': 0,
  'Dec': 0,
};

for (final sale in sales) {

  if (sale.isVoided || sale.isRefunded) {
  continue;
}

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final month =
      months[
          sale.createdAt.month -
              1];

  totals[month] =
      (totals[month] ?? 0) +
          sale.total;
}

return totals.entries
    .map(
      (e) => SalesTrendModel(
        label: e.key,
        sales: e.value,
      ),
    )
    .toList();


}
}
