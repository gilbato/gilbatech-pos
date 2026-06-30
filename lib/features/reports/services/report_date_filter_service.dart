import '../models/report_period.dart';

class ReportDateFilterService {
  ReportDateFilterService._();

  //////////////////////////////////////////////////
  // MATCH PERIOD
  //////////////////////////////////////////////////

  static bool matchesPeriod({
    required DateTime date,
    required ReportPeriod period,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final now = DateTime.now();

    switch (period) {
      //////////////////////////////////////////////////
      // TODAY
      //////////////////////////////////////////////////

      case ReportPeriod.today:
        return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;

      //////////////////////////////////////////////////
      // LAST 7 DAYS
      //////////////////////////////////////////////////

      case ReportPeriod.week:
        return date.isAfter(
          now.subtract(
            const Duration(
              days: 7,
            ),
          ),
        );

      //////////////////////////////////////////////////
      // CURRENT MONTH
      //////////////////////////////////////////////////

      case ReportPeriod.month:
        return date.year == now.year &&
            date.month == now.month;

      //////////////////////////////////////////////////
      // LAST 3 MONTHS
      //////////////////////////////////////////////////

      case ReportPeriod.quarter:
        return date.isAfter(
          DateTime(
            now.year,
            now.month - 3,
            now.day,
          ),
        );

      //////////////////////////////////////////////////
      // LAST 6 MONTHS
      //////////////////////////////////////////////////

      case ReportPeriod.sixMonths:
        return date.isAfter(
          DateTime(
            now.year,
            now.month - 6,
            now.day,
          ),
        );

      //////////////////////////////////////////////////
      // CURRENT YEAR
      //////////////////////////////////////////////////

      case ReportPeriod.year:
        return date.year == now.year;

      //////////////////////////////////////////////////
      // LAST 5 YEARS
      //////////////////////////////////////////////////

      case ReportPeriod.fiveYears:
        return date.isAfter(
          DateTime(
            now.year - 5,
            now.month,
            now.day,
          ),
        );

      //////////////////////////////////////////////////
      // ALL TIME
      //////////////////////////////////////////////////

      case ReportPeriod.allTime:
        return true;

      //////////////////////////////////////////////////
      // CUSTOM RANGE
      //////////////////////////////////////////////////

      case ReportPeriod.custom:
        if (startDate == null ||
            endDate == null) {
          return true;
        }

        return !date.isBefore(
                 startDate,
               ) &&
               !date.isAfter(
                 endDate,
               );
    }
  }
}