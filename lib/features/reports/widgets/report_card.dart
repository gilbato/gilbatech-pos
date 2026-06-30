import 'package:flutter/material.dart';

class ReportCard extends StatelessWidget {

  final String title;

  final String value;

  final IconData icon;

  final VoidCallback? onTap;

  const ReportCard({

    super.key,

    required this.title,

    required this.value,

    required this.icon,

    this.onTap,
  });

  @override
  Widget build(
      BuildContext context) {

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

          color:
              Colors.white,

          borderRadius:
              BorderRadius.circular(
            18,
          ),

          boxShadow: [

            BoxShadow(

              color:
                  Colors.black
                      .withValues(alpha:
                .04,
              ),

              blurRadius:
                  8,
            ),
          ],
        ),

        child: Row(

          children: [

            CircleAvatar(

              radius: 28,

              child: Icon(
                icon,
              ),
            ),

            const SizedBox(
              width: 14,
            ),

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Text(

                    title,

                    style:
                        TextStyle(

                      color:
                          Colors
                              .grey
                              .shade700,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(

                    value,

                    style:
                        const TextStyle(

                      fontSize:
                          20,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
            ),
          ],
        ),
      ),
    );
  }
}