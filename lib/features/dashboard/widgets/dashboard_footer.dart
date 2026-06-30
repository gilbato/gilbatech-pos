import 'package:flutter/material.dart';

class DashboardFooter
    extends StatelessWidget {
  const DashboardFooter({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 30,
      ),
      child: Center(
        child: Text(
          'Gilbatech POS\nVersion 1.0.0',
          textAlign:
              TextAlign.center,
        ),
      ),
    );
  }
}