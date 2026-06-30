import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../dashboard/utils/dashboard_constants.dart';

class TransactionKpiStrip extends StatelessWidget {
final double total;
final int totalItems;
final double balance;
final double refundedAmount;
final String currencySymbol;

const TransactionKpiStrip({
super.key,
required this.total,
required this.totalItems,
required this.balance,
required this.refundedAmount,
required this.currencySymbol,
});

String money(double value) {
return NumberFormat(
'#,##0.00',
).format(value);
}

@override
Widget build(BuildContext context) {
final width =
MediaQuery.of(context).size.width;


final isDesktop = width >= 900;
final isTablet =
    width >= 600 && width < 900;

return GridView.count(
  shrinkWrap: true,
  physics:
      const NeverScrollableScrollPhysics(),

  crossAxisCount:
      isDesktop ? 4 : 2,

  crossAxisSpacing: 14,
  mainAxisSpacing: 14,

  childAspectRatio:
      isDesktop
          ? 1.45
          : isTablet
              ? 1.05
              : 0.82,

  children: [
    _buildKpiCard(
      title: 'Total Value',
      value:
          '$currencySymbol ${money(total)}',
      icon:
          Icons.payments_rounded,
      color:
          DashboardConstants.successColor,
    ),

    _buildKpiCard(
      title: 'Items Sold',
      value:
          totalItems.toString(),
      icon:
          Icons.inventory_2_rounded,
      color:
          AppColors.primary,
    ),

    _buildKpiCard(
      title:
          balance > 0
              ? 'Customer Debt'
              : 'No Debt',
      value:
          '$currencySymbol ${money(balance)}',
      icon:
          Icons
              .account_balance_wallet_rounded,
      color:
          balance > 0
              ? DashboardConstants.creditColor
              : DashboardConstants.successColor,
    ),

    _buildKpiCard(
      title: 'Refunded',
      value:
          '$currencySymbol ${money(refundedAmount)}',
      icon:
          Icons.undo_rounded,
      color:
          DashboardConstants.refundColor,
    ),
  ],
);


}

Widget _buildKpiCard({
required String title,
required String value,
required IconData icon,
required Color color,
}) {
return Container(
padding:
const EdgeInsets.all(18),


  decoration: BoxDecoration(
    color: Colors.white,

    borderRadius:
        BorderRadius.circular(24),

    border: Border.all(
      color:
          DashboardConstants.borderColor,
    ),

    boxShadow: [
      BoxShadow(
        color:
            Colors.black.withValues(
          alpha: 0.05,
        ),
        blurRadius: 12,
        offset:
            const Offset(0, 4),
      ),
    ],
  ),

  child: Column(
    crossAxisAlignment:
        CrossAxisAlignment.start,

    children: [
      Container(
        width: 52,
        height: 52,

        decoration:
            BoxDecoration(
          color:
              color.withValues(
            alpha: 0.12,
          ),
          borderRadius:
              BorderRadius.circular(
            16,
          ),
        ),

        child: Icon(
          icon,
          color: color,
          size: 26,
        ),
      ),

      const SizedBox(
        height: 14,
      ),

      Text(
        title,
        maxLines: 2,
        overflow:
            TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight:
              FontWeight.w600,
          color:
              Colors.grey.shade600,
        ),
      ),

      const SizedBox(
        height: 8,
      ),

      Expanded(
        child: Align(
          alignment:
              Alignment.bottomLeft,
          child: FittedBox(
            fit:
                BoxFit.scaleDown,
            alignment:
                Alignment.centerLeft,
            child: Text(
              value,
              style:
                  const TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.w900,
                color:
                    Color(
                  0xFF111827,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  ),
);


}
}
