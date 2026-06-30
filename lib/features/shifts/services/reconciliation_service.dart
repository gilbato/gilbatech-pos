import '../models/reconciliation_model.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/models/dashboard_summary_model.dart';

class ReconciliationService {

ReconciliationService._();

//////////////////////////////////////////////////
// BUILD REPORT
//////////////////////////////////////////////////

static Future<
ReconciliationModel>
generate({

required DashboardSummaryModel
dashboard,

required double actualCash,

required double openingCash,

}) async {

final expected=

openingCash +

dashboard.todayCash;

final variance=

actualCash -
expected;

return ReconciliationModel(

cash:
dashboard.todayCash,

mobile:
dashboard.todayMobile,

bank:
dashboard.todayBank,

card:
dashboard.todayCard,

credit:
dashboard.todayOutstandingCredit,

expectedCash:
expected,

actualCash:
actualCash,

variance:
variance,

totalSales:
dashboard.todaySales,

totalProfit:
dashboard.todayProfit,

totalTransactions:
dashboard.todayTransactions,

createdAt:
DateTime.now(),

);

}

}