import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/reports_service.dart';

//////////////////////////////////////////////////
// REFUNDS
//////////////////////////////////////////////////

import '../../refunds/services/refund_service.dart';

class ReportsScreen
    extends StatefulWidget {
  const ReportsScreen({
    super.key,
  });

  @override
  State<ReportsScreen>
      createState() =>
          _ReportsScreenState();
}

class _ReportsScreenState
    extends State<ReportsScreen> {
  //////////////////////////////////////////////////
  // SALES
  //////////////////////////////////////////////////

  double todaySales = 0;

  double todayProfit = 0;

  double weeklySales = 0;

  double monthlySales = 0;

  //////////////////////////////////////////////////
  // REFUNDS
  //////////////////////////////////////////////////

  double totalRefunds = 0;

  //////////////////////////////////////////////////
  // INVENTORY
  //////////////////////////////////////////////////

  double inventoryValue = 0;

  //////////////////////////////////////////////////
  // PAYMENTS
  //////////////////////////////////////////////////

  double creditSales = 0;

  double cashSales = 0;

  double mobileSales = 0;

  double bankSales = 0;

  //////////////////////////////////////////////////
  // COUNTS
  //////////////////////////////////////////////////

  int todayOrders = 0;

  int totalProducts = 0;

  int lowStockCount = 0;

  int heldSalesCount = 0;

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool isLoading = true;

  bool isRefreshing = false;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadReports();
  }

  //////////////////////////////////////////////////
  // REFRESH
  //////////////////////////////////////////////////

  Future<void> refresh() async {
    if (isRefreshing) {
      return;
    }

    try {
      setState(() {
        isRefreshing = true;
      });

      await loadReports();
    } finally {
      if (mounted) {
        setState(() {
          isRefreshing =
              false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // LOAD REPORTS
  //////////////////////////////////////////////////

  Future<void>
      loadReports() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      //////////////////////////////////////////////////
      // SALES
      //////////////////////////////////////////////////

      final sales =
          await ReportsService
              .getTodaySales();

      final profit =
          await ReportsService
              .getTodayProfit();

      final orders =
          await ReportsService
              .getTodayOrders();

      final weekly =
          await ReportsService
              .getWeeklySales();

      final monthly =
          await ReportsService
              .getMonthlySales();

      //////////////////////////////////////////////////
      // INVENTORY
      //////////////////////////////////////////////////

      final inventory =
          await ReportsService
              .getInventoryValue();

      final products =
          await ReportsService
              .getTotalProducts();

      final lowStock =
          await ReportsService
              .getLowStockProducts();

      final heldSales =
          await ReportsService
              .getHeldSalesCount();

      //////////////////////////////////////////////////
      // PAYMENTS
      //////////////////////////////////////////////////

      final credit =
          await ReportsService
              .getCreditSalesTotal();

      final cash =
          await ReportsService
              .getCashSalesTotal();

      final mobile =
          await ReportsService
              .getMobileSalesTotal();

      final bank =
          await ReportsService
              .getBankSalesTotal();

      //////////////////////////////////////////////////
      // REFUNDS
      //////////////////////////////////////////////////

      final refunds =
          await RefundService
              .getTotalRefundAmount();

      //////////////////////////////////////////////////
      // UPDATE
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

      setState(() {
        todaySales = sales;

        todayProfit = profit;

        todayOrders = orders;

        weeklySales = weekly;

        monthlySales = monthly;

        inventoryValue =
            inventory;

        totalProducts =
            products;

        lowStockCount =
            lowStock.length;

        heldSalesCount =
            heldSales;

        creditSales =
            credit;

        cashSales = cash;

        mobileSales =
            mobile;

        bankSales = bank;

        totalRefunds =
            refunds;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        '[REPORTS ERROR] $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });
    }
  }

  //////////////////////////////////////////////////
  // MONEY
  //////////////////////////////////////////////////

  String formatMoney(
    double value,
  ) {
    try {
      return NumberFormat(
        '#,##0.00',
      ).format(
        value,
      );
    } catch (_) {
      return '0.00';
    }
  }

  //////////////////////////////////////////////////
  // KPI CARD
  //////////////////////////////////////////////////

  Widget buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(
        20,
      ),

      decoration: BoxDecoration(
        color:
            Colors.white,

        borderRadius:
            BorderRadius.circular(
          28,
        ),

        border: Border.all(
          color:
              DashboardConstants
                  .borderColor,
        ),

        boxShadow:
            DashboardConstants
                .cardShadow,
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 58,

            height: 58,

            decoration:
                BoxDecoration(
              color:
                  color
                      .withValues(alpha:
                0.10,
              ),

              borderRadius:
                  BorderRadius.circular(
                20,
              ),
            ),

            child: Icon(
              icon,

              color: color,

              size: 28,
            ),
          ),

          const SizedBox(height: 20),

          //////////////////////////////////////////////////
          // VALUE
          //////////////////////////////////////////////////

          FittedBox(
            fit:
                BoxFit.scaleDown,

            alignment:
                Alignment.centerLeft,

            child: Text(
              value,

              maxLines: 1,

              style:
                  TextStyle(
                fontSize: 22,

                fontWeight:
                    FontWeight.w800,

                color: color,
              ),
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          Text(
            title,

            style: TextStyle(
              fontSize: 13,

              fontWeight:
                  FontWeight.w600,

              color: Colors
                  .grey
                  .shade700,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // GRID
  //////////////////////////////////////////////////

  Widget buildGrid(
    List<Widget> children,
  ) {
    return GridView.builder(
      shrinkWrap: true,

      physics:
          const NeverScrollableScrollPhysics(),

      itemCount:
          children.length,

      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,

        crossAxisSpacing: 14,

        mainAxisSpacing: 14,

        childAspectRatio:
            0.75,
      ),

      itemBuilder:
          (
            context,
            index,
          ) {
        return children[index];
      },
    );
  }

  //////////////////////////////////////////////////
  // SECTION TITLE
  //////////////////////////////////////////////////

  Widget buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 18,
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children: [
          Text(
            title,

            style: const TextStyle(
              fontSize: 20,

              fontWeight:
                  FontWeight.w800,

              color:
                  Color(
                0xFF111827,
              ),
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(
            subtitle,

            style: TextStyle(
              fontSize: 13,

              height: 1.5,

              color: Colors
                  .grey
                  .shade600,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // HEADER
  //////////////////////////////////////////////////

  Widget buildHeader() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(
        26,
      ),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin:
              Alignment.topLeft,

          end:
              Alignment.bottomRight,

          colors: [
            AppColors.primary,

            const Color(
              0xFF1E3A8A,
            ),
          ],
        ),

        borderRadius:
            BorderRadius.circular(
          32,
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black
                    .withValues(alpha:
              0.08,
            ),

            blurRadius: 20,

            offset:
                const Offset(
              0,
              10,
            ),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children: [
          //////////////////////////////////////////////////
          // TITLE
          //////////////////////////////////////////////////

          const Text(
            'Business Intelligence Center',

            style: TextStyle(
              fontSize: 28,

              fontWeight:
                  FontWeight.w800,

              color: Colors.white,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          //////////////////////////////////////////////////
          // DESCRIPTION
          //////////////////////////////////////////////////

          Text(
            'Enterprise analytics for sales governance, financial monitoring, refunds, inventory and institutional business intelligence.',

            style: TextStyle(
              fontSize: 13,

              height: 1.6,

              color: Colors.white
                  .withValues(alpha:
                0.84,
              ),
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          DashboardConstants
              .backgroundColor,

      //////////////////////////////////////////////////
      // APP BAR
      //////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,

        backgroundColor:
            Colors.white,

        foregroundColor:
            DashboardConstants
                .secondaryColor,

        centerTitle: true,

        title: const Text(
          'Enterprise Reports',

          style: TextStyle(
            fontWeight:
                FontWeight.w700,
          ),
        ),

        actions: [
          IconButton(
            tooltip:
                'Refresh',

            onPressed:
                refresh,

            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
        ],
      ),

      //////////////////////////////////////////////////
      // BODY
      //////////////////////////////////////////////////

      body:
          isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
              : RefreshIndicator(
                  onRefresh:
                      refresh,

                  child:
                      SingleChildScrollView(
                    physics:
                        const BouncingScrollPhysics(),

                    padding:
                        const EdgeInsets.all(
                      18,
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [
                        //////////////////////////////////////////////////
                        // HEADER
                        //////////////////////////////////////////////////

                        buildHeader(),

                        const SizedBox(
                          height: 30,
                        ),

                        //////////////////////////////////////////////////
                        // SALES
                        //////////////////////////////////////////////////

                        buildSectionTitle(
                          'Sales Intelligence',
                          'Executive sales analytics and revenue governance.',
                        ),

                        buildGrid([
                          buildKpiCard(
                            title:
                                'Today Sales',

                            value:
                                'TSh ${formatMoney(todaySales)}',

                            icon:
                                Icons.point_of_sale_rounded,

                            color:
                                DashboardConstants
                                    .salesColor,
                          ),

                          buildKpiCard(
                            title:
                                'Today Profit',

                            value:
                                'TSh ${formatMoney(todayProfit)}',

                            icon:
                                Icons.trending_up_rounded,

                            color:
                                DashboardConstants
                                    .profitColor,
                          ),

                          buildKpiCard(
                            title:
                                'Weekly Sales',

                            value:
                                'TSh ${formatMoney(weeklySales)}',

                            icon:
                                Icons.calendar_view_week_rounded,

                            color:
                                DashboardConstants
                                    .primaryColor,
                          ),

                          buildKpiCard(
                            title:
                                'Monthly Sales',

                            value:
                                'TSh ${formatMoney(monthlySales)}',

                            icon:
                                Icons.calendar_month_rounded,

                            color:
                                DashboardConstants
                                    .mobileMoneyColor,
                          ),
                        ]),

                        const SizedBox(
                          height: 34,
                        ),

                        //////////////////////////////////////////////////
                        // REFUNDS
                        //////////////////////////////////////////////////

                        buildSectionTitle(
                          'Refund Governance',
                          'Financial recovery and refund monitoring analytics.',
                        ),

                        buildGrid([
                          buildKpiCard(
                            title:
                                'Total Refunds',

                            value:
                                'TSh ${formatMoney(totalRefunds)}',

                            icon:
                                Icons.undo_rounded,

                            color:
                                DashboardConstants
                                    .refundColor,
                          ),

                          buildKpiCard(
                            title:
                                'Held Sales',

                            value:
                                heldSalesCount
                                    .toString(),

                            icon:
                                Icons.pause_circle_rounded,

                            color:
                                DashboardConstants
                                    .warningColor,
                          ),
                        ]),

                        const SizedBox(
                          height: 34,
                        ),

                        //////////////////////////////////////////////////
                        // INVENTORY
                        //////////////////////////////////////////////////

                        buildSectionTitle(
                          'Inventory Intelligence',
                          'Institutional inventory and operational visibility.',
                        ),

                        buildGrid([
                          buildKpiCard(
                            title:
                                'Products',

                            value:
                                totalProducts
                                    .toString(),

                            icon:
                                Icons.inventory_2_rounded,

                            color:
                                DashboardConstants
                                    .inventoryColor,
                          ),

                          buildKpiCard(
                            title:
                                'Low Stock',

                            value:
                                lowStockCount
                                    .toString(),

                            icon:
                                Icons.warning_amber_rounded,

                            color:
                                DashboardConstants
                                    .warningColor,
                          ),

                          buildKpiCard(
                            title:
                                'Inventory Value',

                            value:
                                'TSh ${formatMoney(inventoryValue)}',

                            icon:
                                Icons.payments_rounded,

                            color:
                                DashboardConstants
                                    .successColor,
                          ),

                          buildKpiCard(
                            title:
                                'Orders Today',

                            value:
                                todayOrders
                                    .toString(),

                            icon:
                                Icons.receipt_long_rounded,

                            color:
                                DashboardConstants
                                    .creditColor,
                          ),
                        ]),

                        const SizedBox(
                          height: 34,
                        ),

                        //////////////////////////////////////////////////
                        // PAYMENTS
                        //////////////////////////////////////////////////

                        buildSectionTitle(
                          'Payment Analytics',
                          'Enterprise payment channel performance tracking.',
                        ),

                        buildGrid([
                          buildKpiCard(
                            title:
                                'Cash Payments',

                            value:
                                'TSh ${formatMoney(cashSales)}',

                            icon:
                                Icons.money_rounded,

                            color:
                                DashboardConstants
                                    .successColor,
                          ),

                          buildKpiCard(
                            title:
                                'Mobile Money',

                            value:
                                'TSh ${formatMoney(mobileSales)}',

                            icon:
                                Icons.phone_android_rounded,

                            color:
                                DashboardConstants
                                    .mobileMoneyColor,
                          ),

                          buildKpiCard(
                            title:
                                'Bank Payments',

                            value:
                                'TSh ${formatMoney(bankSales)}',

                            icon:
                                Icons.account_balance_rounded,

                            color:
                                DashboardConstants
                                    .primaryColor,
                          ),

                          buildKpiCard(
                            title:
                                'Credit Sales',

                            value:
                                'TSh ${formatMoney(creditSales)}',

                            icon:
                                Icons.credit_score_rounded,

                            color:
                                DashboardConstants
                                    .creditColor,
                          ),
                        ]),

                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}