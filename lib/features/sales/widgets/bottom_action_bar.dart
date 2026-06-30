import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class BottomActionBar extends StatelessWidget {

  final VoidCallback onHold;
  final VoidCallback onRecall;
  final VoidCallback onPay;

  final String total;

  const BottomActionBar({

    super.key,

    required this.onHold,
    required this.onRecall,
    required this.onPay,
    required this.total,

  });

  @override
  Widget build(BuildContext context){

    return SafeArea(

      child: Container(

        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(

          color: Colors.white,

          boxShadow: [

            BoxShadow(

              color: Colors.grey.shade200,

              blurRadius: 10,

              offset: const Offset(0,-2),

            ),

          ],

        ),

        child: Column(

          mainAxisSize: MainAxisSize.min,

          children:[

            //////////////////////////////////////////////
            // HOLD + RECALL
            //////////////////////////////////////////////

            Row(

              children:[

                Expanded(

                  child: SizedBox(

                    height:55,

                    child: OutlinedButton.icon(

                      onPressed:onHold,

                      icon:const Icon(
                        Icons.pause,
                      ),

                      label:const Text(

                        'Hold',

                        style:TextStyle(

                          fontWeight:
                              FontWeight.w600,

                        ),

                      ),

                      style:
                      OutlinedButton.styleFrom(

                        shape:

                        RoundedRectangleBorder(

                          borderRadius:
                          BorderRadius.circular(
                            14,
                          ),

                        ),

                      ),

                    ),

                  ),

                ),

                const SizedBox(width:12),

                Expanded(

                  child: SizedBox(

                    height:55,

                    child: OutlinedButton.icon(

                      onPressed:onRecall,

                      icon:const Icon(
                        Icons.history,
                      ),

                      label:const Text(

                        'Recall',

                        style:TextStyle(

                          fontWeight:
                              FontWeight.w600,

                        ),

                      ),

                      style:
                      OutlinedButton.styleFrom(

                        shape:

                        RoundedRectangleBorder(

                          borderRadius:
                          BorderRadius.circular(
                            14,
                          ),

                        ),

                      ),

                    ),

                  ),

                ),

              ],

            ),

            const SizedBox(height:14),

            //////////////////////////////////////////////
            // PAY BUTTON
            //////////////////////////////////////////////

            SizedBox(

              width:double.infinity,

              height:70,

              child:ElevatedButton.icon(

                onPressed:onPay,

                icon:const Icon(
                  Icons.payment,
                  size:28,
                ),

                label:Column(

                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children:[

                    const Text(

                      'Pay Sale',

                      style:TextStyle(

                        fontSize:22,

                        fontWeight:
                            FontWeight.bold,

                      ),

                    ),

                    Text(

                      total,

                      style:const TextStyle(

                        fontSize:14,

                      ),

                    ),

                  ],

                ),

                style:
                ElevatedButton.styleFrom(

                  backgroundColor:
                      AppColors.primary,

                  foregroundColor:
                      Colors.white,

                  elevation:4,

                  shape:

                  RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(
                      16,
                    ),

                  ),

                ),

              ),

            )

          ],

        ),

      ),

    );

  }

}