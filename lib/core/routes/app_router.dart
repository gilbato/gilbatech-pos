import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// AUTH
//////////////////////////////////////////////////

import '../../features/auth/models/user_role.dart';
import '../../features/auth/screens/login_screen.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../features/dashboard/screens/dashboard_screen.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../../features/sales/screens/sales_screen.dart';

//////////////////////////////////////////////////
// CUSTOMERS
//////////////////////////////////////////////////

import '../../features/customers/screens/customers_screen.dart';

//////////////////////////////////////////////////
// REPORTS
//////////////////////////////////////////////////

import '../../features/reports/screens/analytics_dashboard_screen.dart';
import '../../features/reports/screens/daily_business_statement_screen.dart';
import '../../features/reports/screens/enterprise_reports_dashboard.dart';
//////////////////////////////////////////////////
// SALES HISTORY
//////////////////////////////////////////////////



//////////////////////////////////////////////////
// BACKUP
//////////////////////////////////////////////////

import '../../features/backup/screens/backup_screen.dart';

//////////////////////////////////////////////////
// ROUTES
//////////////////////////////////////////////////

import 'app_routes.dart';

class AppRouter {

  //////////////////////////////////////////////////
  // GENERATE ROUTE
  //////////////////////////////////////////////////

  static Route<dynamic> generateRoute(
    RouteSettings settings,
  ) {

    //////////////////////////////////////////////////
    // ARGUMENTS
    //////////////////////////////////////////////////

    final args =
        settings.arguments
            as Map<String,dynamic>?;

    //////////////////////////////////////////////////
    // ROLE
    //////////////////////////////////////////////////

    final UserRole currentRole =
        args?['currentRole']
            ?? UserRole.owner;

    //////////////////////////////////////////////////
    // ROUTING
    //////////////////////////////////////////////////

    switch (settings.name) {

      //////////////////////////////////////////////////
      // LOGIN
      //////////////////////////////////////////////////

      case AppRoutes.login:

        return MaterialPageRoute(

          builder: (_) =>
              const LoginScreen(),

        );

      //////////////////////////////////////////////////
      // DASHBOARD
      //////////////////////////////////////////////////

      case AppRoutes.dashboard:

        return MaterialPageRoute(

          builder: (_) =>
              const DashboardScreen(),

        );

      //////////////////////////////////////////////////
      // SALES
      //////////////////////////////////////////////////

      case AppRoutes.sales:

        return MaterialPageRoute(

          builder: (_) =>
              const SalesScreen(),

        );
      
      

      //////////////////////////////////////////////////
      // CUSTOMERS
      //////////////////////////////////////////////////

      case AppRoutes.customers:

        return MaterialPageRoute(

          builder: (_) =>
              CustomersScreen(
                currentRole:
                    currentRole,
              ),

        );

      //////////////////////////////////////////////////
      // ANALYTICS
      //////////////////////////////////////////////////

      case AppRoutes.analytics:

        return MaterialPageRoute(

          builder: (_) =>
              const AnalyticsDashboardScreen(),

        );

      case AppRoutes.dailyBusinessStatement:
  return MaterialPageRoute(
    builder: (_) =>
        const DailyBusinessStatementScreen(),
  ); 

    case AppRoutes.enterpriseReports:
  return MaterialPageRoute(
    builder: (_) =>
        const EnterpriseReportsDashboard(),
  );

      //////////////////////////////////////////////////
      // BACKUP
      //////////////////////////////////////////////////

      case AppRoutes.backup:

        return MaterialPageRoute(

          builder: (_) =>
              const BackupScreen(),

        );

      //////////////////////////////////////////////////
      // UNKNOWN
      //////////////////////////////////////////////////

      default:

        return MaterialPageRoute(

          builder: (_) => Scaffold(

            appBar: AppBar(
              title: const Text(
                'Routing Error',
              ),
            ),

            body: Center(

              child: Padding(

                padding:
                    const EdgeInsets.all(
                  20,
                ),

                child: Text(

                  'Route not found:\n\n${settings.name}',

                  textAlign:
                      TextAlign.center,

                  style:
                      const TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.w600,
                  ),

                ),

              ),

            ),

          ),

        );
    }
  }
}