import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

class TransactionInfoCard extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final IconData icon;

  final String title;

  final String value;

  final Color? valueColor;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const TransactionInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(
          bottom: 14,
        ),

        padding: const EdgeInsets.all(
          18,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          border: Border.all(
            color:
                DashboardConstants
                    .borderColor,
          ),

          boxShadow:
              DashboardConstants
                  .cardShadow,
        ),

        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            //////////////////////////////////////////////////
            // ICON
            //////////////////////////////////////////////////

            Container(
              width: 52,
              height: 52,

              decoration:
                  BoxDecoration(
                color:
                    AppColors.primary
                        .withValues(alpha:
                  0.10,
                ),

                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),

              child: Icon(
                icon,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(
              width: 16,
            ),

            //////////////////////////////////////////////////
            // CONTENT
            //////////////////////////////////////////////////

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [
                  //////////////////////////////////////////////////
                  // TITLE
                  //////////////////////////////////////////////////

                  Text(
                    title,

                    style: TextStyle(
                      fontSize: 12,

                      fontWeight:
                          FontWeight.w600,

                      color: Colors
                          .grey
                          .shade600,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  //////////////////////////////////////////////////
                  // VALUE
                  //////////////////////////////////////////////////

                  Text(
                    value,

                    maxLines: 3,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style: TextStyle(
                      fontSize: 15,

                      fontWeight:
                          FontWeight.w700,

                      color:
                          valueColor ??
                              DashboardConstants
                                  .secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}