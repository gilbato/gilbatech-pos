import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class SalesTrendChart extends StatelessWidget {
  const SalesTrendChart({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(24),
        border: Border.all(
          color:
              Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 12,
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.show_chart,
                size: 28,
              ),
              SizedBox(width: 10),
              Text(
                'SALES TREND',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 25,
          ),

          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData:
                    FlGridData(
                  show: true,
                ),
                borderData:
                    FlBorderData(
                  show: false,
                ),

                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,

                    spots: const [
                      FlSpot(0, 10),
                      FlSpot(1, 15),
                      FlSpot(2, 12),
                      FlSpot(3, 25),
                      FlSpot(4, 18),
                      FlSpot(5, 30),
                      FlSpot(6, 28),
                    ],

                    barWidth: 4,

                    dotData:
                        FlDotData(
                      show: true,
                    ),
                  ),
                ],

                titlesData:
                    FlTitlesData(
                  bottomTitles:
                      AxisTitles(
                    sideTitles:
                        SideTitles(
                      showTitles: true,
                      getTitlesWidget:
                          (
                        value,
                        meta,
                      ) {
                        const days = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];

                        if (value <
                                0 ||
                            value >
                                6) {
                          return const SizedBox();
                        }

                        return Text(
                          days[value
                              .toInt()],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}