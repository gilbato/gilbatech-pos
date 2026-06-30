import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/sales_trend_model.dart';

class SalesTrendCard extends StatelessWidget {
  final List<SalesTrendModel> trend;

  const SalesTrendCard({
    super.key,
    required this.trend,
  });

  @override
  Widget build(BuildContext context) {
    if (trend.isEmpty) {
      return const SizedBox();
    }

    final double maxSales = trend
        .map((e) => e.sales)
        .reduce(
          (a, b) => a > b ? a : b,
        );

    final double interval =
        maxSales <= 0
            ? 1000
            : maxSales / 5;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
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
              'Sales Trend',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            SizedBox(
              height: 260,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: maxSales * 1.15,

                  borderData:
                      FlBorderData(
                    show: false,
                  ),

                  gridData:
                      FlGridData(
                    show: true,
                    drawVerticalLine:
                        false,
                    horizontalInterval:
                        interval,
                  ),

                  titlesData:
                      FlTitlesData(
                    topTitles:
                        const AxisTitles(),

                    rightTitles:
                        const AxisTitles(),

                    leftTitles:
                        AxisTitles(
                      sideTitles:
                          SideTitles(
                        showTitles:
                            true,
                        reservedSize:
                            50,
                        interval:
                            interval,
                        getTitlesWidget:
                            (
                          value,
                          meta,
                        ) {
                          return Text(
                            _formatAxis(
                              value,
                            ),
                            style:
                                const TextStyle(
                              fontSize:
                                  10,
                              color:
                                  Colors.grey,
                            ),
                          );
                        },
                      ),
                    ),

                    bottomTitles:
                        AxisTitles(
                      sideTitles:
                          SideTitles(
                        showTitles:
                            true,

                        getTitlesWidget:
                            (
                          value,
                          meta,
                        ) {
                          final index =
                              value.toInt();

                          if (index <
                                  0 ||
                              index >=
                                  trend.length) {
                            return const SizedBox();
                          }

                          return Padding(
                            padding:
                                const EdgeInsets.only(
                              top: 8,
                            ),
                            child: Text(
                              trend[index]
                                  .label,
                              style:
                                  const TextStyle(
                                fontSize:
                                    11,
                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  lineTouchData:
                      LineTouchData(
                    enabled: true,

                    touchTooltipData:
                        LineTouchTooltipData(
                      getTooltipItems:
                          (
                        touchedSpots,
                      ) {
                        return touchedSpots
                            .map(
                          (
                            spot,
                          ) {
                            return LineTooltipItem(
                              _formatCurrency(
                                spot.y,
                              ),
                              const TextStyle(
                                color:
                                    Colors.white,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            );
                          },
                        ).toList();
                      },
                    ),
                  ),

                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,

                      barWidth: 4,

                      isStrokeCapRound:
                          true,

                      gradient:
                          LinearGradient(
                        colors: [
                          Colors.blue.shade700,
                          Colors.blue.shade400,
                        ],
                      ),

                      dotData:
                          FlDotData(
                        show: true,
                      ),

                      belowBarData:
                          BarAreaData(
                        show: true,
                        gradient:
                            LinearGradient(
                          begin:
                              Alignment
                                  .topCenter,
                          end:
                              Alignment
                                  .bottomCenter,
                          colors: [
                            Colors.blue
                                .withValues(
                              alpha: 0.25,
                            ),
                            Colors.blue
                                .withValues(
                              alpha: 0.02,
                            ),
                          ],
                        ),
                      ),

                      spots:
                          List.generate(
                        trend.length,
                        (
                          index,
                        ) {
                          return FlSpot(
                            index
                                .toDouble(),
                            trend[index]
                                .sales,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatAxis(
    double value,
  ) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }

    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }

    return value
        .toStringAsFixed(
      0,
    );
  }

  static String _formatCurrency(
    double value,
  ) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    }

    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }

    return value
        .toStringAsFixed(
      0,
    );
  }
}