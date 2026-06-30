import 'package:flutter/material.dart';

import '../models/report_period.dart';

class ReportPeriodSelector
    extends StatelessWidget {

  final ReportPeriod selected;

  final ValueChanged<ReportPeriod>
      onChanged;

  const ReportPeriodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return SizedBox(
      height: 45,
      child: ListView(
        scrollDirection:
            Axis.horizontal,
        children: [

          _chip(
            ReportPeriod.today,
            'Today',
          ),

          _chip(
            ReportPeriod.week,
            'Week',
          ),

          _chip(
            ReportPeriod.month,
            'Month',
          ),

          _chip(
            ReportPeriod.quarter,
            'Quarter',
          ),

          _chip(
            ReportPeriod.sixMonths,
            '6 Months',
          ),

          _chip(
            ReportPeriod.year,
            'Year',
          ),

          _chip(
            ReportPeriod.fiveYears,
            '5 Years',
          ),

          _chip(
            ReportPeriod.allTime,
            'All Time',
          ),
        ],
      ),
    );
  }

  Widget _chip(
    ReportPeriod period,
    String label,
  ) {
    final selectedChip =
        selected == period;

    return Padding(
      padding:
          const EdgeInsets.only(
        right: 8,
      ),
      child: ChoiceChip(
        label: Text(label),
        selected:
            selectedChip,
        onSelected: (_) {
          onChanged(period);
        },
      ),
    );
  }
}