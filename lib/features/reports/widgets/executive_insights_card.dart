import 'package:flutter/material.dart';

import '../models/executive_insight_model.dart';

class ExecutiveInsightsCard
    extends StatelessWidget {

  final List<ExecutiveInsightModel>
      insights;

  const ExecutiveInsightsCard({
    super.key,
    required this.insights,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(
          16,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Text(
              'Executive Insights',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ...insights.map(
              (insight) {

                IconData icon;

                switch (
                  insight.type.name
                ) {

                  case 'positive':
                    icon =
                        Icons.check_circle;
                    break;

                  case 'warning':
                    icon =
                        Icons.warning;
                    break;

                  default:
                    icon =
                        Icons.info;
                }

                return ListTile(
                  dense: true,
                  leading:
                      Icon(icon),
                  title:
                      Text(
                    insight.message,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}