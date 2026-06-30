import 'package:flutter/material.dart';

import '../models/recommendation_model.dart';

class RecommendationsCard
    extends StatelessWidget {

  final List<RecommendationModel>
      recommendations;

  const RecommendationsCard({
    super.key,
    required this.recommendations,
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
              'Recommended Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ...recommendations.map(
              (item) =>
                  ListTile(
                dense: true,
                leading:
                    const Icon(
                  Icons.task_alt,
                ),
                title:
                    Text(
                  item.title,
                ),
                subtitle:
                    Text(
                  item.description,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}