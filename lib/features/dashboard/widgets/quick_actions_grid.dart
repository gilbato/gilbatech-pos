import 'package:flutter/material.dart';

import '../utils/dashboard_constants.dart';

class QuickActionsGrid extends StatelessWidget {
  final bool isCashier;

  final VoidCallback openSales;
  final VoidCallback openProducts;
  final VoidCallback openCustomers;
  final VoidCallback openReports;

  const QuickActionsGrid({
    super.key,
    required this.isCashier,
    required this.openSales,
    required this.openProducts,
    required this.openCustomers,
    required this.openReports,
  });

  @override
  Widget build(BuildContext context) {
    final actions = <_ActionData>[
      _ActionData(
        title: 'New Sale',
        icon: Icons.point_of_sale_rounded,
        color: Colors.green,
        onTap: openSales,
      ),

      _ActionData(
        title: 'Products',
        icon: Icons.inventory_2_rounded,
        color: Colors.blue,
        onTap: openProducts,
      ),

      _ActionData(
        title: 'Customers',
        icon: Icons.people_alt_rounded,
        color: Colors.orange,
        onTap: openCustomers,
      ),

      if (!isCashier)
        _ActionData(
          title: 'Reports',
          icon: Icons.bar_chart_rounded,
          color: Colors.deepPurple,
          onTap: openReports,
        ),
    ];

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
                Icons.flash_on_rounded,
                color:
                    DashboardConstants.primary,
              ),

              SizedBox(width: 8),

              Expanded(
                child: Text(
                  'QUICK ACTIONS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                    letterSpacing: .5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // GRID
          //////////////////////////////////////////////////

          GridView.builder(
            shrinkWrap: true,

            physics:
                const NeverScrollableScrollPhysics(),

            itemCount: actions.length,

            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,

              crossAxisSpacing: 12,

              mainAxisSpacing: 12,

              // Fixed height prevents overflow
              mainAxisExtent: 180,
            ),

            itemBuilder:
                (context, index) {
              final action =
                  actions[index];

              return _ActionTile(
                title: action.title,
                icon: action.icon,
                color: action.color,
                onTap: action.onTap,
              );
            },
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
// ACTION DATA
//////////////////////////////////////////////////

class _ActionData {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionData({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

//////////////////////////////////////////////////
// ACTION TILE
//////////////////////////////////////////////////

class _ActionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,

      child: InkWell(
        borderRadius:
            BorderRadius.circular(22),

        onTap: onTap,

        child: Container(
          padding:
              const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color:
                color.withValues(
              alpha: 0.08,
            ),

            borderRadius:
                BorderRadius.circular(
              22,
            ),

            border: Border.all(
              color:
                  color.withValues(
                alpha: 0.15,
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
                width: 60,
                height: 60,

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
                  icon,
                  color: color,
                  size: 30,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              //////////////////////////////////////////////////
              // TITLE
              //////////////////////////////////////////////////

              Text(
                title,

                textAlign:
                    TextAlign.center,

                maxLines: 2,

                overflow:
                    TextOverflow
                        .ellipsis,

                style:
                    const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              //////////////////////////////////////////////////
              // ARROW
              //////////////////////////////////////////////////

              Icon(
                Icons
                    .arrow_forward_rounded,
                color: color,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}