import 'package:flutter/material.dart';

class ReportActionTile
    extends StatelessWidget {

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ReportActionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    return InkWell(
      onTap: onTap,

      borderRadius:
          BorderRadius.circular(
        18,
      ),

      child: Container(
        padding:
            const EdgeInsets.all(
          18,
        ),

        decoration:
            BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            18,
          ),
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,

          children: [

            Icon(
              icon,
              size: 30,
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              title,
              textAlign:
                  TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}