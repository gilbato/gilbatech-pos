import 'package:flutter/material.dart';

class DashboardLoading
    extends StatelessWidget {
  const DashboardLoading({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return ListView.builder(
      itemCount: 5,
      itemBuilder:
          (_, __) => Container(
        margin:
            const EdgeInsets.all(12),
        height: 160,
        decoration:
            BoxDecoration(
          color:
              Colors.grey.shade200,
          borderRadius:
              BorderRadius.circular(
            20,
          ),
        ),
      ),
    );
  }
}