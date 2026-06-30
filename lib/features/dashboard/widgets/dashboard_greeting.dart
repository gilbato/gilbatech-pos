import 'package:flutter/material.dart';

class DashboardGreeting
    extends StatelessWidget {
  final String name;

  const DashboardGreeting({
    super.key,
    required this.name,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final hour =
        DateTime.now().hour;

    String greeting =
        'Good Morning';

    if (hour >= 12) {
      greeting =
          'Good Afternoon';
    }

    if (hour >= 17) {
      greeting =
          'Good Evening';
    }

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style:
              Theme.of(context)
                  .textTheme
                  .titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style:
              Theme.of(context)
                  .textTheme
                  .headlineSmall,
        ),
      ],
    );
  }
}