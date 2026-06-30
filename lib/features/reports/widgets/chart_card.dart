import 'package:flutter/material.dart';

class ChartCard
    extends StatelessWidget {

  final Widget child;

  final String title;

  const ChartCard({

    super.key,

    required this.child,

    required this.title,
  });

  @override
  Widget build(
      BuildContext context){

    return Container(

      margin:
          const EdgeInsets.only(
        bottom:16,
      ),

      padding:
          const EdgeInsets.all(
        16,
      ),

      decoration:
          BoxDecoration(

        color:
            Colors.white,

        borderRadius:
            BorderRadius.circular(
          18,
        ),

        boxShadow:[

          BoxShadow(

            color:
                Colors.black
                    .withValues(alpha:
              .04,
            ),

            blurRadius:
                8,
          )
        ],
      ),

      child:
          Column(

        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children:[

          Text(

            title,

            style:
                const TextStyle(

              fontSize:
                  18,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height:20,
          ),

          child,
        ],
      ),
    );
  }
}