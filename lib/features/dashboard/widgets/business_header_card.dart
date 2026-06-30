
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dashboard_summary_model.dart';

class BusinessHeaderCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const BusinessHeaderCard({
    super.key,
    required this.summary,
  });

  Color get _statusColor {
    switch (summary.licenseStatus.toLowerCase()) {
      case 'active':
        return Colors.greenAccent;
      case 'expired':
        return Colors.redAccent;
      case 'trial':
        return Colors.orangeAccent;
      default:
        return Colors.white;
    }
  }

  String get _formattedSales {
    return '${summary.currencySymbol} '
        '${NumberFormat('#,##0.00').format(summary.todaySales)}';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0D47A1),
            Color(0xFF1565C0),
            Color(0xFF2196F3),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: .25),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          ////////////////////////////////////////////////////
          // HEADER
          ////////////////////////////////////////////////////

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLogo(),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.shopName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize:
                            width < 400 ? 24 : 30,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      summary.ownerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildLicenseChip(),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Divider(
            color: Colors.white.withValues(alpha: .20),
          ),

          const SizedBox(height: 20),

          ////////////////////////////////////////////////////
          // KPI ROW
          ////////////////////////////////////////////////////

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: _MetricCard(
                  title: "Today's Sales",
                  value: _formattedSales,
                  icon:
                      Icons.point_of_sale_rounded,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                flex: 5,
                child: _MetricCard(
                  title: "License",
                  value:
                      summary.licenseStatus,
                  icon: Icons
                      .workspace_premium_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          ////////////////////////////////////////////////////
          // EXPIRY
          ////////////////////////////////////////////////////

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white
                  .withValues(alpha: .12),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_available,
                  color: Colors.white70,
                  size: 18,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    summary.licenseExpiry
                            .trim()
                            .isEmpty
                        ? 'License Expiry: Not Available'
                        : 'License Expiry: ${summary.licenseExpiry}',
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(alpha: .15),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: summary.logoPath.isNotEmpty &&
              File(summary.logoPath)
                  .existsSync()
          ? ClipOval(
              child: Image.file(
                File(summary.logoPath),
                fit: BoxFit.cover,
              ),
            )
          : const Icon(
              Icons.storefront,
              size: 40,
              color: Color(0xFF1565C0),
            ),
    );
  }

  Widget _buildLicenseChip() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color:
            Colors.white.withValues(alpha: .15),
        borderRadius:
            BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_rounded,
            color: _statusColor,
            size: 18,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              '${summary.licenseType} • ${summary.licenseStatus}',
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight:
                    FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            Colors.white.withValues(alpha: .14),
        borderRadius:
            BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white
                  .withValues(alpha: .15),
            ),
            child: Icon(
              icon,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            title,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 6),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment:
                Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight:
                    FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

