import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';
import '../models/profitability_model.dart';

class ProfitabilityCard
    extends StatelessWidget {

  final ProfitabilityModel data;

  const ProfitabilityCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Card(
      elevation: 0,
      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
          20,
        ),
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(
          20,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Text(
              'Profitability',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            _currencyRow(
              'Revenue',
              data.revenue,
            ),

            _currencyRow(
              'Cost Of Goods',
              data.costOfGoods,
            ),

            _currencyRow(
              'Gross Profit',
              data.grossProfit,
            ),

            _percentageRow(
              'Gross Margin',
              data.grossMargin,
            ),

            _currencyRow(
              'Net Profit',
              data.netProfit,
            ),

            const SizedBox(
              height: 20,
            ),

            ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                10,
              ),
              child:
                  LinearProgressIndicator(
                value:
                    (data.grossMargin /
                            100)
                        .clamp(
                  0.0,
                  1.0,
                ),
                minHeight: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currencyRow(
    String title,
    double value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [

          Text(title),

          FutureBuilder<String>(
            future:
                CurrencyHelper.money(
              value,
            ),
            builder: (
              context,
              snapshot,
            ) {
              return Text(
                snapshot.data ??
                    '0.00',
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.bold,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _percentageRow(
    String title,
    double value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(title),
          Text(
            '${value.toStringAsFixed(1)}%',
            style:
                const TextStyle(
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}