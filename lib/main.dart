import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

//////////////////////////////////////////////////
// PROVIDERS
//////////////////////////////////////////////////

import 'features/sales/providers/cart_provider.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import 'core/bootstrap/app_bootstrap_service.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_constants.dart';

//////////////////////////////////////////////////
// LICENSE
//////////////////////////////////////////////////

import 'core/license/guards/license_guard.dart';
import 'core/license/services/license_service.dart';

//////////////////////////////////////////////////
// AUTH
//////////////////////////////////////////////////

import 'features/auth/models/user_model.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/services/auth_service.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import 'features/dashboard/screens/dashboard_screen.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import 'features/audit_logs/services/audit_log_service.dart';

//////////////////////////////////////////////////
// SYNC
//////////////////////////////////////////////////

import 'features/sync/services/recovery_service.dart';
import 'features/sync/services/sync_service.dart';

//////////////////////////////////////////////////
// GLOBAL NAVIGATOR
//////////////////////////////////////////////////

final GlobalKey<NavigatorState>
navigatorKey =
GlobalKey<NavigatorState>();

//////////////////////////////////////////////////
// MAIN
//////////////////////////////////////////////////

Future<void> main() async {
  runZonedGuarded(() async {
    //////////////////////////////////////////////////
    // FLUTTER BINDING
    //////////////////////////////////////////////////

    WidgetsFlutterBinding.ensureInitialized();

    //////////////////////////////////////////////////
    // BOOTSTRAP
    //////////////////////////////////////////////////

    await AppBootstrapService.initialize();

    //////////////////////////////////////////////////
    // LICENSE
    //////////////////////////////////////////////////

    await LicenseService.initialize();

    //////////////////////////////////////////////////
    // RECOVERY
    //////////////////////////////////////////////////

    await RecoveryService.repairPendingTransactions();

    //////////////////////////////////////////////////
    // START SYNC
    //////////////////////////////////////////////////

    SyncService.start();

    //////////////////////////////////////////////////
    // FLUTTER ERRORS
    //////////////////////////////////////////////////

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);

      unawaited(
        AuditLogService.logSystemEvent(
          action: 'FLUTTER_ERROR',
          description: details.exceptionAsString(),
          metadata: {
            'stack': details.stack?.toString(),
          },
        ),
      );
    };

    //////////////////////////////////////////////////
    // PLATFORM ERRORS
    //////////////////////////////////////////////////

    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        AuditLogService.logSystemEvent(
          action: 'PLATFORM_ERROR',
          description: error.toString(),
          metadata: {
            'stack': stack.toString(),
          },
        ),
      );

      return true;
    };

    //////////////////////////////////////////////////
    // RUN APP
    //////////////////////////////////////////////////

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>(
            create: (_) => CartProvider(),
          ),
        ],
        child: const GilbatechPOSApp(),
      ),
    );
  }, (error, stack) {
    unawaited(
      AuditLogService.logSystemEvent(
        action: 'ZONE_ERROR',
        description: error.toString(),
        metadata: {
          'stack': stack.toString(),
        },
      ),
    );
  });
}
//////////////////////////////////////////////////
// APP
//////////////////////////////////////////////////

class GilbatechPOSApp
extends StatefulWidget{

const GilbatechPOSApp({
super.key,
});

@override
State<GilbatechPOSApp>
createState()=>

_GilbatechPOSAppState();

}

class _GilbatechPOSAppState
extends State<GilbatechPOSApp>
with WidgetsBindingObserver{

@override
void initState(){

super.initState();

WidgetsBinding
.instance
.addObserver(this);

}

@override
void dispose(){

SyncService.stop();

WidgetsBinding
.instance
.removeObserver(this);

super.dispose();

}

@override
void didChangeAppLifecycleState(
AppLifecycleState state,
){

unawaited(

AuditLogService
.logSystemEvent(

action:
'APP_STATE',

description:
state.name,

),

);

}

@override
Widget build(
BuildContext context,
){

return MaterialApp(

navigatorKey:
navigatorKey,

debugShowCheckedModeBanner:
false,

title:
AppConstants.appName,

theme:
AppTheme.lightTheme,

initialRoute:'/',

onGenerateRoute:
AppRouter.generateRoute,

routes:{

'/':(_)=>

const SplashRouter(),

},

);

}

}

//////////////////////////////////////////////////
// SPLASH ROUTER
//////////////////////////////////////////////////

class SplashRouter
extends StatefulWidget{

const SplashRouter({
super.key,
});

@override
State<SplashRouter>
createState()=>

_SplashRouterState();

}

class _SplashRouterState
extends State<SplashRouter>{

@override
void initState(){

super.initState();

initialize();

}

Future<void>
initialize()
async{

try{

await Future.delayed(

const Duration(
milliseconds:1200,
),

);

if(!mounted)return;

final allowed=

await LicenseGuard
.checkAccess(
context,
);

if(!mounted)return;

if(!allowed){
return;
}

final UserModel?
currentUser=

await AuthService
.getCurrentUser();

if(!mounted)return;

final destination=

currentUser != null &&
currentUser.isActive

? const DashboardScreen()

: const LoginScreen();

Navigator.of(
context,
).pushReplacement(

MaterialPageRoute(

builder:(_)=>
destination,

),

);

}catch(e){

debugPrint(
'Startup error: $e',
);

Navigator.of(
context,
).pushReplacement(

MaterialPageRoute(

builder:(_)=>

const LoginScreen(),

),

);

}

}

@override
Widget build(
BuildContext context,
){

return Scaffold(

backgroundColor:
AppColors.primary,

body:

const Center(

child:

CircularProgressIndicator(
color:
Colors.white,
),

),

);

}

}