import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/models/dashboard_summary_model.dart';

class DailyReportService {

DailyReportService._();

//////////////////////////////////////////////////
// GENERATE
//////////////////////////////////////////////////

static Future<String>
generate({

required DashboardSummaryModel
dashboard,

}) async {

final buffer=
StringBuffer();

buffer.writeln(
'DAILY BUSINESS REPORT',
);

buffer.writeln(
'======================',
);

buffer.writeln(
'Date: ${DateFormat(
'dd MMM yyyy'
).format(
DateTime.now(),
)}',
);

buffer.writeln('');

buffer.writeln(
'SALES',
);

buffer.writeln(
'Total Sales: ${dashboard.formattedTodaySales}',
);

buffer.writeln(
'Profit: ${dashboard.formattedTodayProfit}',
);

buffer.writeln(
'Transactions: ${dashboard.todayTransactions}',
);

buffer.writeln('');

buffer.writeln(
'PAYMENTS',
);

buffer.writeln(
'Cash: ${dashboard.formattedCash}',
);

buffer.writeln(
'Mobile: ${dashboard.formattedMobile}',
);

buffer.writeln(
'Bank: ${dashboard.formattedBank}',
);

buffer.writeln(
'Card: ${dashboard.formattedCard}',
);

buffer.writeln('');

buffer.writeln(
'CREDIT',
);

buffer.writeln(
'Outstanding: '
'${dashboard.formattedOutstandingCredit}',
);

buffer.writeln('');

buffer.writeln(
'INVENTORY',
);

buffer.writeln(
'Low Stock: '
'${dashboard.lowStockCount}',
);

buffer.writeln(
'Out Of Stock: '
'${dashboard.outOfStockCount}',
);

return buffer.toString();

}

}