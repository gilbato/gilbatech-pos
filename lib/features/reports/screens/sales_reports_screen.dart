
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_service.dart';

import '../../settings/services/settings_service.dart';

class SalesReportsScreen extends StatefulWidget {
  const SalesReportsScreen({
    super.key,
  });

  @override
  State<SalesReportsScreen> createState() =>
      _SalesReportsScreenState();
}

class _SalesReportsScreenState
    extends State<SalesReportsScreen> {
  bool loading = true;

  List<SaleModel> sales = [];

  //////////////////////////////////////////////////
  // KPI
  //////////////////////////////////////////////////

  double todaySales = 0;
  double todayProfit = 0;

  double weeklySales = 0;
  double monthlySales = 0;

  double creditSales = 0;

  int todayTransactions = 0;

  //////////////////////////////////////////////////
  // ANALYTICS
  //////////////////////////////////////////////////

  double totalTax = 0;
  double totalDiscount = 0;

  int refundedSales = 0;
  int voidedSales = 0;

  int managerApprovals = 0;

  int totalItemsSold = 0;

  //////////////////////////////////////////////////
  // PAYMENTS
  //////////////////////////////////////////////////

  double cashSales = 0;
  double mobileSales = 0;
  double bankSales = 0;
  double cardSales = 0;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadReport();
  }

  //////////////////////////////////////////////////
  // MONEY
  //////////////////////////////////////////////////

  Future<String> money(
    double amount,
  ) async {
    return SettingsService
        .formatCurrency(
      amount,
    );
  }

  //////////////////////////////////////////////////
  // LOAD REPORT
  //////////////////////////////////////////////////

  Future<void> loadReport() async {
    try {
      final loadedSales =
          await SalesService
              .getSales();

      final loadedTodaySales =
          await SalesService
              .getTodaySalesTotal();

      final loadedTodayProfit =
          await SalesService
              .getTodayProfitTotal();

      final loadedTodayCount =
          await SalesService
              .getTodaySalesCount();

      final loadedWeeklySales =
          await SalesService
              .getWeeklySalesTotal();

      final loadedMonthlySales =
          await SalesService
              .getMonthlySalesTotal();

      final loadedCreditSales =
          await SalesService
              .getCreditSalesTotal();

      final loadedCashSales =
          await SalesService
              .getTodayCashTotal();

      final loadedMobileSales =
          await SalesService
              .getTodayMobileTotal();

      final loadedBankSales =
          await SalesService
              .getTodayBankTotal();

      final loadedCardSales =
          await SalesService
              .getTodayCardTotal();

      double tax = 0;
      double discount = 0;

      int refunds = 0;
      int voids = 0;

      int approvals = 0;

      int items = 0;

      for (final sale in loadedSales) {
        tax += sale.taxAmount;

        discount +=
            sale.discountAmount;

        items += sale.totalItems;

        if (sale.isRefunded) {
          refunds++;
        }

        if (sale.isVoided) {
          voids++;
        }

        if (sale.managerApproved) {
          approvals++;
        }
      }

      if (!mounted) return;

      setState(() {
        sales = loadedSales;

        todaySales =
            loadedTodaySales;

        todayProfit =
            loadedTodayProfit;

        todayTransactions =
            loadedTodayCount;

        weeklySales =
            loadedWeeklySales;

        monthlySales =
            loadedMonthlySales;

        creditSales =
            loadedCreditSales;

        cashSales =
            loadedCashSales;

        mobileSales =
            loadedMobileSales;

        bankSales =
            loadedBankSales;

        cardSales =
            loadedCardSales;

        totalTax = tax;

        totalDiscount =
            discount;

        refundedSales =
            refunds;

        voidedSales = voids;

        managerApprovals =
            approvals;

        totalItemsSold =
            items;

        loading = false;
      });
    } catch (e) {
      debugPrint(
        'REPORT ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  //////////////////////////////////////////////////
  // KPI CARD
  //////////////////////////////////////////////////

  Widget metricCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 3,
      child: Padding(
        padding:
            const EdgeInsets.all(
          16,
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children: [
            Icon(
              icon,
              size: 36,
              color:
                  AppColors.primary,
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              value,
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(
              height: 6,
            ),

            Text(
              title,
              textAlign:
                  TextAlign.center,
            ),
          ],
        ),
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
    if (loading) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor:
          AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Sales Reports',
        ),
        actions: [
          IconButton(
            onPressed:
                loadReport,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadReport,
        child: ListView(
          padding:
              const EdgeInsets.all(
            16,
          ),
          children: [

            //////////////////////////////////////////////////
            // KPI GRID
            //////////////////////////////////////////////////

            GridView.count(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),

              crossAxisCount: 2,

              crossAxisSpacing:
                  10,

              mainAxisSpacing:
                  10,

              childAspectRatio:
                  1.4,

              children: [

                metricCard(
                  title:
                      'Today Sales',
                  value:
                      todaySales
                          .toStringAsFixed(
                    2,
                  ),
                  icon:
                      Icons.attach_money,
                ),

                metricCard(
                  title:
                      'Today Profit',
                  value:
                      todayProfit
                          .toStringAsFixed(
                    2,
                  ),
                  icon:
                      Icons.trending_up,
                ),

                metricCard(
                  title:
                      'Transactions',
                  value:
                      todayTransactions
                          .toString(),
                  icon:
                      Icons.receipt,
                ),

                metricCard(
                  title:
                      'Weekly Sales',
                  value:
                      weeklySales
                          .toStringAsFixed(
                    2,
                  ),
                  icon:
                      Icons.calendar_view_week,
                ),

                metricCard(
                  title:
                      'Monthly Sales',
                  value:
                      monthlySales
                          .toStringAsFixed(
                    2,
                  ),
                  icon:
                      Icons.calendar_month,
                ),

                metricCard(
                  title:
                      'Credit Sales',
                  value:
                      creditSales
                          .toStringAsFixed(
                    2,
                  ),
                  icon:
                      Icons.credit_score,
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),

            //////////////////////////////////////////////////
            // ANALYTICS
            //////////////////////////////////////////////////

            Card(
              child: Padding(
                padding:
                    const EdgeInsets
                        .all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [

                    const Text(
                      'Sales Analytics',
                      style:
                          TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const Divider(),

                    Text(
                      'Tax Collected: $totalTax',
                    ),

                    Text(
                      'Discount Given: $totalDiscount',
                    ),

                    Text(
                      'Items Sold: $totalItemsSold',
                    ),

                    Text(
                      'Refunds: $refundedSales',
                    ),

                    Text(
                      'Voids: $voidedSales',
                    ),

                    Text(
                      'Manager Approvals: $managerApprovals',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            //////////////////////////////////////////////////
            // PAYMENT BREAKDOWN
            //////////////////////////////////////////////////

            Card(
              child: Padding(
                padding:
                    const EdgeInsets
                        .all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [

                    const Text(
                      'Payment Breakdown',
                      style:
                          TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const Divider(),

                    Text(
                      'Cash: $cashSales',
                    ),

                    Text(
                      'Mobile: $mobileSales',
                    ),

                    Text(
                      'Bank: $bankSales',
                    ),

                    Text(
                      'Card: $cardSales',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            //////////////////////////////////////////////////
            // RECENT SALES
            //////////////////////////////////////////////////

            const Text(
              'Recent Sales',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            ...sales.take(20).map(
              (sale) {
                return Card(
                  child: ListTile(
                    leading:
                        const Icon(
                      Icons.shopping_cart,
                    ),

                    title: Text(
                      sale.receiptNumber,
                    ),

                    subtitle:
                        Text(
                      '${sale.cashierName}\n${sale.customerName}',
                    ),

                    trailing:
                        Text(
                      sale.total
                          .toStringAsFixed(
                        2,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

