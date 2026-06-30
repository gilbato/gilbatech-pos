import 'package:flutter/material.dart';
import '../models/report_period.dart';

import '../models/daily_business_statement_model.dart';
import '../services/daily_business_statement_service.dart';

class DailyBusinessStatementScreen
    extends StatefulWidget {
  const DailyBusinessStatementScreen({
    super.key,
  });

  @override
  State<
      DailyBusinessStatementScreen>
      createState() =>
          _DailyBusinessStatementScreenState();
}

class _DailyBusinessStatementScreenState
    extends State<
        DailyBusinessStatementScreen> {
  DailyBusinessStatementModel?
      statement;
  ReportPeriod selectedPeriod =
    ReportPeriod.today;   

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {

  setState(() {
    isLoading = true;
  });

  final data =
      await DailyBusinessStatementService
          .generate(
    period:
        selectedPeriod,
  );

  if (!mounted) {
    return;
  }

  setState(() {
    statement = data;
    isLoading = false;
  });
}
  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
  '${selectedPeriod.name.toUpperCase()} BUSINESS REPORT',
),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    final s = statement!;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding:
            const EdgeInsets.all(16),

        children: [
  Wrap(
  spacing: 8,

  children: [

    _periodChip(
      ReportPeriod.today,
      'Today',
    ),

    _periodChip(
      ReportPeriod.week,
      'Week',
    ),

    _periodChip(
      ReportPeriod.month,
      'Month',
    ),

    _periodChip(
      ReportPeriod.year,
      'Year',
    ),
  ],
),

const SizedBox(
  height: 16,
),
          //////////////////////////////////////////////////
          // BUSINESS HEALTH
          //////////////////////////////////////////////////

          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              child: Column(
                children: [

                  const Text(
                    'Business Health',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(
                    '${s.profitMargin.toStringAsFixed(1)}%',
                    style:
                        const TextStyle(
                      fontSize: 32,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          //////////////////////////////////////////////////
          // SALES
          //////////////////////////////////////////////////

          _sectionTitle(
            'Sales Summary',
          ),

          _summaryCard([
            _row(
              'Gross Sales',
              s.grossSales,
            ),
            _row(
              'Net Sales',
              s.netSales,
            ),
            _row(
              'Profit',
              s.totalProfit,
            ),
            _row(
              'Tax',
              s.totalTax,
            ),
            _row(
              'Discounts',
              s.totalDiscounts,
            ),
            _row(
              'Refunds',
              s.totalRefunds,
            ),
          ]),

          //////////////////////////////////////////////////
          // OPERATIONS
          //////////////////////////////////////////////////

          _sectionTitle(
            'Operations',
          ),

          _summaryCard([
            _rowText(
              'Transactions',
              s.transactions
                  .toString(),
            ),
            _rowText(
              'Products Sold',
              s.productsSold
                  .toString(),
            ),
            _rowText(
              'Customers',
              s.customers
                  .toString(),
            ),
            _rowText(
              'Held Sales',
              s.heldSales
                  .toString(),
            ),
          ]),

          //////////////////////////////////////////////////
          // PAYMENTS
          //////////////////////////////////////////////////

          _sectionTitle(
            'Payment Breakdown',
          ),

          _summaryCard([
            _row(
              'Cash',
              s.cashSales,
            ),
            _row(
              'Mobile',
              s.mobileSales,
            ),
            _row(
              'Bank',
              s.bankSales,
            ),
            _row(
              'Card',
              s.cardSales,
            ),
            _row(
              'Credit',
              s.creditSales,
            ),
          ]),

          //////////////////////////////////////////////////
          // INVENTORY
          //////////////////////////////////////////////////

          _sectionTitle(
            'Inventory',
          ),

          _summaryCard([
            _row(
              'Inventory Value',
              s.inventoryValue,
            ),
            _rowText(
              'Low Stock',
              s.lowStockProducts
                  .toString(),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    String title,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        top: 12,
        bottom: 8,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }

  Widget _summaryCard(
    List<Widget> children,
  ) {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(
          16,
        ),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _row(
    String title,
    double value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(title),
          Text(
            value
                .toStringAsFixed(2),
          ),
        ],
      ),
    );
  }

 Widget _rowText(
  String title,
  String value,
) {
  return Padding(
    padding:
        const EdgeInsets.symmetric(
      vertical: 6,
    ),
    child: Row(
      mainAxisAlignment:
          MainAxisAlignment
              .spaceBetween,
      children: [
        Text(title),
        Text(value),
      ],
    ),
  );
}

//////////////////////////////////////////////////
// PERIOD CHIP
//////////////////////////////////////////////////

Widget _periodChip(
  ReportPeriod period,
  String label,
) {
  return ChoiceChip(
    label: Text(label),

    selected:
        selectedPeriod ==
            period,

    onSelected: (_) {

      setState(() {
        selectedPeriod =
            period;
      });

      _load();
    },
  );
}
}