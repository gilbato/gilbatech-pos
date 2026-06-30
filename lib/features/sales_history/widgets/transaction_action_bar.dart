import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

class TransactionActionBar extends StatelessWidget {
  //////////////////////////////////////////////////
  // CALLBACKS
  //////////////////////////////////////////////////

  final VoidCallback onReprint;
  final VoidCallback onShareWhatsApp;
  final VoidCallback onRefund;
  final VoidCallback onVoid;

  //////////////////////////////////////////////////
  // STATES
  //////////////////////////////////////////////////

  final bool isRefunding;
  final bool isVoiding;
  final bool isSharing;

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  final bool isRefunded;
  final bool isVoided;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const TransactionActionBar({
    super.key,
    required this.onReprint,
    required this.onShareWhatsApp,
    required this.onRefund,
    required this.onVoid,
    required this.isRefunding,
    required this.isVoiding,
    required this.isSharing,
    required this.isRefunded,
    required this.isVoided,
  });

  //////////////////////////////////////////////////
  // TRANSACTION STATUS
  //////////////////////////////////////////////////

  String get statusText {
    if (isRefunded) {
      return 'Refunded Transaction';
    }

    if (isVoided) {
      return 'Voided Transaction';
    }

    return 'Active Transaction';
  }

  //////////////////////////////////////////////////
  // STATUS COLOR
  //////////////////////////////////////////////////

  Color get statusColor {
    if (isRefunded) {
      return DashboardConstants.refundColor;
    }

    if (isVoided) {
      return DashboardConstants.dangerColor;
    }

    return DashboardConstants.successColor;
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    final bool isDesktop =
        MediaQuery.of(context).size.width > 700;

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(24),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(30),

          border: Border.all(
            color:
                DashboardConstants.borderColor,
          ),

          boxShadow:
              DashboardConstants.cardShadow,
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            //////////////////////////////////////////////////
            // HEADER
            //////////////////////////////////////////////////

            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,

                  decoration:
                      BoxDecoration(
                    color:
                        AppColors.primary
                            .withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),

                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color:
                        AppColors.primary,
                    size: 28,
                  ),
                ),

                const SizedBox(
                  width: 16,
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      const Text(
                        'Governance Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.w800,
                          color:
                              Color(0xFF111827),
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              FontWeight.w600,
                          color:
                              Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),

                  decoration:
                      BoxDecoration(
                    color:
                        statusColor
                            .withValues(
                      alpha: 0.10,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),
                  ),

                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // GOVERNANCE NOTICE
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(16),

              decoration:
                  BoxDecoration(
                color:
                    DashboardConstants
                        .backgroundColor,

                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),

              child: Row(
                children: [
                  Icon(
                    Icons.verified_user_rounded,
                    color:
                        AppColors.primary,
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  const Expanded(
                    child: Text(
                      'All actions are protected by audit logs, inventory controls and governance approval workflows.',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // ACTIONS
            //////////////////////////////////////////////////

            Wrap(
              spacing: 14,
              runSpacing: 14,

              children: [
                _buildActionButton(
                  label: 'Reprint',
                  icon:
                      Icons.print_rounded,
                  color:
                      AppColors.primary,
                  onPressed:
                      onReprint,
                  width:
                      isDesktop ? 170 : 150,
                ),

                _buildActionButton(
                  label: 'WhatsApp',
                  icon:
                      Icons.share_rounded,
                  color:
                      DashboardConstants
                          .successColor,
                  onPressed:
                      onShareWhatsApp,
                  loading:
                      isSharing,
                  width:
                      isDesktop ? 170 : 150,
                ),

                if (!isRefunded &&
                    !isVoided)
                  _buildActionButton(
                    label: 'Refund',
                    icon:
                        Icons.undo_rounded,
                    color:
                        DashboardConstants
                            .refundColor,
                    onPressed:
                        onRefund,
                    loading:
                        isRefunding,
                    width:
                        isDesktop
                            ? 170
                            : 150,
                  ),

                if (!isRefunded &&
                    !isVoided)
                  _buildActionButton(
                    label: 'Void Sale',
                    icon:
                        Icons.block_rounded,
                    color:
                        DashboardConstants
                            .dangerColor,
                    onPressed:
                        onVoid,
                    loading:
                        isVoiding,
                    width:
                        isDesktop
                            ? 170
                            : 150,
                  ),
              ],
            ),

            const SizedBox(
              height: 24,
            ),

            //////////////////////////////////////////////////
            // AUDIT BANNER
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(18),

              decoration:
                  BoxDecoration(
                color:
                    DashboardConstants
                        .warningColor
                        .withValues(
                  alpha: 0.08,
                ),

                borderRadius:
                    BorderRadius.circular(
                  20,
                ),

                border: Border.all(
                  color:
                      DashboardConstants
                          .warningColor
                          .withValues(
                    alpha: 0.20,
                  ),
                ),
              ),

              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Icon(
                    Icons.gavel_rounded,
                    color:
                        DashboardConstants
                            .warningColor,
                  ),

                  const SizedBox(
                    width: 14,
                  ),

                  Expanded(
                    child: Text(
                      'Every governance action is permanently recorded in the enterprise audit ledger. Refunds and voids may require managerial approval depending on your security policy.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.6,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            Colors.orange.shade900,
                      ),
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

  //////////////////////////////////////////////////
  // ACTION BUTTON
  //////////////////////////////////////////////////

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    required double width,
    bool loading = false,
  }) {
    return SizedBox(
      width: width,
      height: 56,

      child: ElevatedButton.icon(
        onPressed:
            loading ? null : onPressed,

        style:
            ElevatedButton.styleFrom(
          elevation: 0,

          backgroundColor: color,

          foregroundColor:
              Colors.white,

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              18,
            ),
          ),
        ),

        icon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child:
                    CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon),

        label: Text(
          label,
          style: const TextStyle(
            fontWeight:
                FontWeight.w700,
          ),
        ),
      ),
    );
  }
}