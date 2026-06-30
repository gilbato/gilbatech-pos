
import 'package:flutter/material.dart';

import '../../auth/models/user_model.dart';
import '../../auth/models/user_role.dart';
import '../../auth/services/auth_service.dart';
import '../../auth/screens/login_screen.dart';

import '../models/dashboard_summary_model.dart';
import '../services/dashboard_service.dart';
import '../utils/dashboard_constants.dart';

import '../widgets/business_header_card.dart';
import '../widgets/today_business_card.dart';
import '../widgets/payment_breakdown_card.dart';
import '../widgets/credit_summary_card.dart';
import '../widgets/receipt_analytics_card.dart';
import '../widgets/inventory_health_card.dart';
import '../widgets/customer_health_card.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/business_alerts_card.dart';
import '../widgets/recent_activity_section.dart';
import '../charts/sales_trend_chart.dart';
import '../widgets/dashboard_footer.dart';
import '../widgets/dashboard_greeting.dart';
import '../widgets/dashboard_loading.dart';
import '../widgets/kpi_summary_grid.dart';

import '../../audit_logs/screens/audit_logs_screen.dart';
import '../../backup/screens/backup_screen.dart';
import '../../customers/screens/customers_screen.dart';
import '../../low_stock/screens/low_stock_screen.dart';
import '../../products/screens/products_screen.dart';
import '../../reports/screens/enterprise_reports_dashboard.dart';
import '../../sales/screens/sales_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../sales_history/screens/sales_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {
  DashboardSummaryModel summary =
      DashboardSummaryModel.empty();

  UserModel? currentUser;

  bool loading = true;

  bool get isCashier =>
      currentUser?.role ==
      UserRole.cashier;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      currentUser =
          await AuthService.getCurrentUser();

      await refreshDashboard();
    } catch (e) {
      debugPrint(
        '[Dashboard Init] $e',
      );
    }
  }

  Future<void> refreshDashboard() async {
    try {
      if (!mounted) return;

      setState(() {
        loading = true;
      });

      currentUser =
          await AuthService.getCurrentUser();

      final data =
          await DashboardService
              .loadDashboardSummary(
        currentUser: currentUser,
      );

      if (!mounted) return;

      setState(() {
        summary = data;
        loading = false;
      });
    } catch (e) {
      debugPrint(
        '[Dashboard Refresh] $e',
      );

      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> open(
    Widget screen,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );

    await refreshDashboard();
  }

  Future<void> openSalesHistory() async {
  if (currentUser == null) return;

  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SalesHistoryScreen(
        currentUserId: currentUser!.id,
        currentUserName: currentUser!.fullName,
        currentUserRole: currentUser!.role.name,
      ),
    ),
  );

  await refreshDashboard();
}

  Future<void>
      openPrinterSettings() async {
    await Navigator.pushNamed(
      context,
      '/printer-settings',
    );

    await refreshDashboard();
  }

 

Future<void> logout() async {
  try {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Logout',
          ),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton.icon(
              icon: const Icon(
                Icons.logout,
              ),
              label: const Text(
                'Logout',
              ),
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    await AuthService.logout();

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            const LoginScreen(),
      ),
      (route) => false,
    );
  } catch (e) {
    debugPrint(
      '[Logout Error] $e',
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Logout failed: $e',
        ),
      ),
    );
  }
}

  Widget notificationIcon() {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(
            Icons.notifications,
          ),
          onPressed: () {},
        ),
        if (summary.notifications > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding:
                  const EdgeInsets.all(5),
              decoration:
                  const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                summary.notifications
                    .toString(),
                style:
                    const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          DashboardConstants.background,

      appBar: AppBar(
        elevation: 0,
        title: Column(
  crossAxisAlignment:
      CrossAxisAlignment.start,
  children: [
    Text(
      summary.shopName,
      style: const TextStyle(
        fontWeight:
            FontWeight.bold,
      ),
    ),
    Text(
      currentUser?.fullName ??
          '',
      style:
          const TextStyle(
        fontSize: 12,
        color:
            Colors.white70,
      ),
    ),
  ],
),
        actions: [
          notificationIcon(),

          PopupMenuButton<String>(
            onSelected:
                (value) async {
              switch (value) {
                case 'settings':
                  await open(
                    const SettingsScreen(),
                  );
                  break;

                case 'backup':
                  await open(
                    const BackupScreen(),
                  );
                  break;

                case 'audit':
                  await open(
                    const AuditLogsScreen(),
                  );
                  break;

                case 'low_stock':
                  await open(
                    const LowStockScreen(),
                  );
                  break;

                case 'sales_history':
                  await openSalesHistory();
                  break;

                case 'printer':
                  await openPrinterSettings();
                  break;

                case 'logout':
                  await logout();
                  break;
              }
            },
            itemBuilder:
                (context) => [
              const PopupMenuItem(
                value: 'settings',
                child:
                    Text('Settings'),
              ),
              const PopupMenuItem(
                value: 'backup',
                child:
                    Text('Backup'),
              ),
              const PopupMenuItem(
                value: 'audit',
                child:
                    Text('Audit Logs'),
              ),
              const PopupMenuItem(
                value: 'low_stock',
                child:
                    Text('Low Stock'),
              ),
              const PopupMenuItem(
                value: 'sales_history',
                child: Text(
                  'Sales History',
                ),
              ),
              const PopupMenuItem(
                value: 'printer',
                child: Text(
                  'Printer Settings',
                ),
              ),
              
               PopupMenuItem<String>(
  value: 'logout',
  child: Row(
    children: const [
      Icon(
        Icons.logout,
        color: Colors.red,
      ),
      SizedBox(
        width: 8,
      ),
      Text(
        'Logout',
      ),
    ],
  ),
),
            ],
          ),
        ],
      ),

      
      body: loading
          ? const DashboardLoading()
          : RefreshIndicator(
              onRefresh:
                  refreshDashboard,
              child: ListView(
                padding:
                    const EdgeInsets.all(
                  DashboardConstants
                      .screenPadding,
                ),
                children: [
  //////////////////////////////////////////////////
  // HEADER
  //////////////////////////////////////////////////

  BusinessHeaderCard(
    summary: summary,
  ),

  const SizedBox(height: 16),

  DashboardGreeting(
    name: currentUser?.fullName ?? 'User',
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // QUICK ACTIONS FIRST
  //////////////////////////////////////////////////

  QuickActionsGrid(
    isCashier: isCashier,

    openSales: () => open(
      const SalesScreen(),
    ),

    openProducts: () => open(
      const ProductsScreen(),
    ),

    openCustomers: () => open(
      CustomersScreen(
        currentRole:
            currentUser?.role ??
            UserRole.cashier,
      ),
    ),

    openReports: () => open(
  const EnterpriseReportsDashboard(),
),
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // KPI OVERVIEW
  //////////////////////////////////////////////////

  KpiSummaryGrid(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // TODAY BUSINESS
  //////////////////////////////////////////////////

  TodayBusinessCard(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // SALES TREND
  //////////////////////////////////////////////////

  const SalesTrendChart(),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // PAYMENT BREAKDOWN
  //////////////////////////////////////////////////

  PaymentBreakdownCard(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // CREDIT MANAGEMENT
  //////////////////////////////////////////////////

  CreditSummaryCard(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // RECEIPT ANALYTICS
  //////////////////////////////////////////////////

  ReceiptAnalyticsCard(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // INVENTORY HEALTH
  //////////////////////////////////////////////////

  InventoryHealthCard(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // CUSTOMER HEALTH
  //////////////////////////////////////////////////

  CustomerHealthCard(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // ALERTS
  //////////////////////////////////////////////////

  BusinessAlertsCard(
    summary: summary,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // RECENT ACTIVITY
  //////////////////////////////////////////////////

  RecentActivitySection(
    logs: summary.recentLogs,
    onRefresh: refreshDashboard,
  ),

  const SizedBox(height: 20),

  //////////////////////////////////////////////////
  // FOOTER
  //////////////////////////////////////////////////

  const DashboardFooter(),

  const SizedBox(height: 30),
],
              ),
            ),
    );
  }
}

