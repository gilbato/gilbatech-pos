import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/audit_log_model.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

class AuditLogCard
    extends StatelessWidget {

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final AuditLogModel log;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const AuditLogCard({

    super.key,

    required this.log,
  });

  //////////////////////////////////////////////////
  // ACTION
  //////////////////////////////////////////////////

  String get action =>

      log.action
          .toLowerCase();

  //////////////////////////////////////////////////
  // ICON
  //////////////////////////////////////////////////

  IconData get icon {

    final map = {

      'login':
      Icons.login_rounded,

      'logout':
      Icons.logout_rounded,

      'sale':
      Icons.point_of_sale_rounded,

      'credit':
      Icons.account_balance_wallet_rounded,

      'refund':
      Icons.undo_rounded,

      'delete':
      Icons.delete_rounded,

      'security':
      Icons.security_rounded,

      'backup':
      Icons.cloud_upload_rounded,

      'product':
      Icons.inventory_2_rounded,

      'customer':
      Icons.groups_rounded,

      'setting':
      Icons.settings_rounded,
    };

    for(

    final key
    in map.keys

    ){

      if(
      action.contains(
          key)
      ){

        return map[
        key
        ]!;
      }
    }

    return Icons.history;
  }

  //////////////////////////////////////////////////
  // COLOR
  //////////////////////////////////////////////////

  Color get color {

    if(
    log.isSecurityEvent
    ){

      return DashboardConstants
          .riskColor;
    }

    if(
    log.isHighSeverity
    ){

      return DashboardConstants
          .dangerColor;
    }

    if(
    action.contains(
        'sale')
    ){

      return DashboardConstants
          .salesColor;
    }

    if(
    action.contains(
        'credit')
    ){

      return DashboardConstants
          .creditColor;
    }

    if(
    action.contains(
        'refund')
    ){

      return DashboardConstants
          .refundColor;
    }

    if(
    action.contains(
        'inventory')
    ){

      return DashboardConstants
          .inventoryColor;
    }

    if(
    action.contains(
        'customer')
    ){

      return DashboardConstants
          .customerColor;
    }

    if(
    action.contains(
        'backup')
    ){

      return DashboardConstants
          .backupColor;
    }

    return DashboardConstants
        .primaryColor;
  }

  //////////////////////////////////////////////////
  // DATE
  //////////////////////////////////////////////////

  String get date {

    return DateFormat(

      'dd MMM yyyy • hh:mm a',

    ).format(
        log.createdAt
    );
  }

  //////////////////////////////////////////////////
  // CHIP
  //////////////////////////////////////////////////

  Widget chip({

    required String text,

    required Color color,

  }){

    return Container(

      padding:

      const EdgeInsets.symmetric(

        horizontal:10,

        vertical:5,
      ),

      decoration:
      BoxDecoration(

        color:
        color.withValues(alpha:
            .10),

        borderRadius:
        BorderRadius.circular(
            14),
      ),

      child:
      Text(

        text,

        style:
        TextStyle(

          fontSize:10,

          fontWeight:
          FontWeight.w700,

          color:color,
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
      BuildContext context){

    return Container(

      margin:
      const EdgeInsets.only(
          bottom:16),

      padding:
      const EdgeInsets.all(
          18),

      decoration:
      BoxDecoration(

        color:
        DashboardConstants
            .surfaceColor,

        borderRadius:
        BorderRadius.circular(
            24),

        border:
        Border.all(

          color:
          DashboardConstants
              .borderColor,
        ),

        boxShadow:[

          BoxShadow(

            color:
            Colors.black
                .withValues(alpha:
                .04),

            blurRadius:10,

            offset:
            const Offset(
                0,4),
          ),
        ],
      ),

      child:
      Row(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children:[

          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(

            width:60,

            height:60,

            decoration:
            BoxDecoration(

              color:
              color.withValues(alpha:
                  .10),

              borderRadius:
              BorderRadius.circular(
                  18),
            ),

            child:
            Icon(

              icon,

              color:color,

              size:28,
            ),
          ),

          const SizedBox(
              width:16),

          //////////////////////////////////////////////////
          // CONTENT
          //////////////////////////////////////////////////

          Expanded(

            child:
            Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children:[

                Row(

                  children:[

                    Expanded(

                      child:
                      Text(

                        log.action,

                        maxLines:1,

                        overflow:
                        TextOverflow
                            .ellipsis,

                        style:
                        const TextStyle(

                          fontSize:16,

                          fontWeight:
                          FontWeight.w800,
                        ),
                      ),
                    ),

                    chip(

                      text:
                      log.severity
                          .toUpperCase(),

                      color:
                      color,
                    ),
                  ],
                ),

                const SizedBox(
                    height:10),

                Text(

                  log.description,

                  style:
                  TextStyle(

                    height:1.5,

                    color:
                    Colors.grey
                        .shade700,
                  ),
                ),

                const SizedBox(
                    height:14),

                Text(

                  '${log.userName} • ${log.userRole}',

                  style:
                  TextStyle(

                    fontWeight:
                    FontWeight.w600,

                    color:
                    Colors.grey
                        .shade700,
                  ),
                ),

                const SizedBox(
                    height:14),

                Wrap(

                  spacing:10,

                  runSpacing:10,

                  children:[

                    chip(

                      text:
                      log.module
                          .toUpperCase(),

                      color:
                      Colors.grey,
                    ),

                    chip(

                      text:
                      log.category
                          .toUpperCase(),

                      color:
                      color,
                    ),

                    if(
                    log.requiresAttention
                    )

                    chip(

                      text:
                      'ATTENTION',

                      color:
                      DashboardConstants
                          .warningColor,
                    ),
                  ],
                ),

                const SizedBox(
                    height:14),

                Text(

                  date,

                  style:
                  TextStyle(

                    fontSize:11,

                    color:
                    Colors.grey
                        .shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}