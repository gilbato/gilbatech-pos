import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PaymentCard extends StatelessWidget {

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool selected;

  const PaymentCard({

    super.key,

    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,

    this.selected=false,

  });

  @override
  Widget build(BuildContext context){

    return InkWell(

      onTap:onTap,

      borderRadius:
          BorderRadius.circular(
        14,
      ),

      child: AnimatedContainer(

        duration:
            const Duration(
          milliseconds:200,
        ),

        padding:
            const EdgeInsets.symmetric(
          horizontal:16,
          vertical:14,
        ),

        decoration: BoxDecoration(

          color: selected
              ? AppColors.primary
                  .withValues(
                  alpha:0.08,
                )
              : Colors.white,

          borderRadius:
              BorderRadius.circular(
            14,
          ),

          border: Border.all(

            color: selected
                ? AppColors.primary
                : Colors.grey.shade300,

            width:
                selected
                    ?1.5
                    :1,

          ),

        ),

        child: Row(

          children:[

            Container(

              width:48,
              height:48,

              decoration:
                  BoxDecoration(

                color: selected
                    ? AppColors.primary
                        .withValues(
                        alpha:0.15,
                      )
                    : Colors.grey.shade100,

                borderRadius:
                    BorderRadius.circular(
                  12,
                ),

              ),

              child: Icon(

                icon,

                color: selected
                    ? AppColors.primary
                    : Colors.grey.shade700,

              ),

            ),

            const SizedBox(
              width:14,
            ),

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children:[

                  Text(

                    title,

                    style: TextStyle(

                      fontWeight:
                          FontWeight.bold,

                      color:
                          selected
                              ?AppColors.primary
                              :Colors.black,

                    ),

                  ),

                  Text(

                    subtitle,

                    style: TextStyle(

                      fontSize:12,

                      color:
                          Colors.grey.shade600,

                    ),

                  ),

                ],

              ),

            ),

            if(selected)

            const Icon(

              Icons.check_circle,

              color:
                  AppColors.primary,

            )

          ],

        ),

      ),

    );

  }

}