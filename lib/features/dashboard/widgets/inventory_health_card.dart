import 'package:flutter/material.dart';

import '../models/dashboard_summary_model.dart';
import '../utils/dashboard_constants.dart';

class InventoryHealthCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const InventoryHealthCard({
    super.key,
    required this.summary,
  });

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
            children: const [
              Icon(
                Icons.inventory,
                color:
                    DashboardConstants.primary,
              ),

              SizedBox(width: 8),

              Text(
                'INVENTORY HEALTH',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                  letterSpacing: .5,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // GRID
          //////////////////////////////////////////////////

          Row(
            children: [
              Expanded(
                child: _InventoryTile(
                  title: 'Products',
                  value: summary
                      .totalProducts
                      .toString(),
                  icon:
                      Icons.inventory_2_outlined,
                  color: Colors.blue,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _InventoryTile(
                  title: 'Low Stock',
                  value: summary
                      .lowStockCount
                      .toString(),
                  icon:
                      Icons.warning_amber_rounded,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// INVENTORY TILE
//////////////////////////////////////////////////

class _InventoryTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _InventoryTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color:
            color.withValues(
          alpha: 0.08,
        ),

        borderRadius:
            BorderRadius.circular(
          20,
        ),

        border: Border.all(
          color:
              color.withValues(
            alpha: 0.12,
          ),
        ),
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 54,
            height: 54,

            decoration: BoxDecoration(
              color:
                  color.withValues(
                alpha: 0.15,
              ),
              shape:
                  BoxShape.circle,
            ),

            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),

          const SizedBox(height: 14),

          //////////////////////////////////////////////////
          // VALUE
          //////////////////////////////////////////////////

          Text(
            value,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          Text(
            title,
            textAlign:
                TextAlign.center,
            style: const TextStyle(
              color:
                  DashboardConstants
                      .textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}