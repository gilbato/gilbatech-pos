import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../audit_logs/models/audit_log_model.dart';
import '../utils/dashboard_constants.dart';

class RecentActivitySection extends StatelessWidget {
  final List<AuditLogModel> logs;
  final Future<void> Function() onRefresh;

  const RecentActivitySection({
    super.key,
    required this.logs,
    required this.onRefresh,
  });

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Colors.red;

      case 'high':
        return Colors.orange;

      case 'warning':
        return Colors.amber;

      case 'info':
        return Colors.blue;

      default:
        return Colors.blueGrey;
    }
  }

  IconData _severityIcon(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Icons.dangerous_rounded;

      case 'high':
        return Icons.warning_amber_rounded;

      case 'warning':
        return Icons.info_outline_rounded;

      default:
        return Icons.history_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration:
          DashboardConstants.cardDecoration(),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          Row(
            children: [
              const Icon(
                Icons.timeline_rounded,
                color:
                    DashboardConstants.primary,
              ),

              const SizedBox(width: 8),

              const Expanded(
                child: Text(
                  'RECENT ACTIVITY',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              IconButton(
                tooltip: 'Refresh',
                onPressed: () async {
                  await onRefresh();
                },
                icon: const Icon(
                  Icons.refresh_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          //////////////////////////////////////////////////
          // EMPTY
          //////////////////////////////////////////////////

          if (logs.isEmpty)
            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(32),

              decoration: BoxDecoration(
                color:
                    Colors.grey.shade50,

                borderRadius:
                    BorderRadius.circular(
                  20,
                ),
              ),

              child: const Column(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 54,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 12),

                  Text(
                    'No recent activity found',
                    style: TextStyle(
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

          //////////////////////////////////////////////////
          // LOGS
          //////////////////////////////////////////////////

          if (logs.isNotEmpty)
            ...logs.take(5).map(
              (log) {
                final color =
                    _severityColor(
                  log.severity,
                );

                return Container(
                  margin:
                      const EdgeInsets.only(
                    bottom: 12,
                  ),

                  padding:
                      const EdgeInsets.all(
                    14,
                  ),

                  decoration:
                      BoxDecoration(
                    color:
                        color.withValues(
                      alpha: 0.05,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),

                    border:
                        Border.all(
                      color:
                          color.withValues(
                        alpha: 0.10,
                      ),
                    ),
                  ),

                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      //////////////////////////////////////////////////
                      // ICON
                      //////////////////////////////////////////////////

                      Container(
                        width: 48,
                        height: 48,

                        decoration:
                            BoxDecoration(
                          color:
                              color.withValues(
                            alpha: 0.15,
                          ),

                          shape:
                              BoxShape.circle,
                        ),

                        child: Icon(
                          _severityIcon(
                            log.severity,
                          ),
                          color: color,
                        ),
                      ),

                      const SizedBox(
                        width: 12,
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
                            Text(
                              log.action
                                      .isEmpty
                                  ? 'Activity'
                                  : log.action,

                              maxLines: 1,

                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style:
                                  const TextStyle(
                                fontSize: 15,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            if (log
                                .description
                                .isNotEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.only(
                                  top: 4,
                                ),

                                child: Text(
                                  log.description,

                                  maxLines: 2,

                                  overflow:
                                      TextOverflow
                                          .ellipsis,

                                  style:
                                      TextStyle(
                                    color: Colors
                                        .grey
                                        .shade700,
                                    height: 1.3,
                                  ),
                                ),
                              ),

                            const SizedBox(
                              height: 8,
                            ),

                            Text(
                              '${log.userName} • ${log.module}',

                              maxLines: 1,

                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style:
                                  TextStyle(
                                fontSize: 12,
                                color: Colors
                                    .grey
                                    .shade600,
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _AuditTag(
                                  label: log
                                      .severity
                                      .toUpperCase(),
                                  color: color,
                                ),

                                if (log
                                    .transactionStatus
                                    .isNotEmpty)
                                  _AuditTag(
                                    label: log
                                        .transactionStatus
                                        .toUpperCase(),
                                    color:
                                        Colors.green,
                                  ),

                                if (log
                                    .category
                                    .isNotEmpty)
                                  _AuditTag(
                                    label: log
                                        .category
                                        .toUpperCase(),
                                    color:
                                        Colors.indigo,
                                  ),

                                if (log
                                    .requiresAttention)
                                  const _AuditTag(
                                    label:
                                        'ATTENTION',
                                    color:
                                        Colors.red,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      //////////////////////////////////////////////////
                      // DATE
                      //////////////////////////////////////////////////

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),

                        decoration:
                            BoxDecoration(
                          color:
                              Colors.white,

                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),

                        child: Text(
                          DateFormat(
                            'dd MMM',
                          ).format(
                            log.createdAt,
                          ),

                          style:
                              TextStyle(
                            fontSize: 11,
                            fontWeight:
                                FontWeight.w600,
                            color: Colors
                                .grey
                                .shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// AUDIT TAG
//////////////////////////////////////////////////

class _AuditTag extends StatelessWidget {
  final String label;
  final Color color;

  const _AuditTag({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),

      decoration: BoxDecoration(
        color:
            color.withValues(
          alpha: 0.10,
        ),

        borderRadius:
            BorderRadius.circular(
          20,
        ),
      ),

      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }
}