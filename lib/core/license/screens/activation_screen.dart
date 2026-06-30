import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../../features/dashboard/screens/dashboard_screen.dart';

//////////////////////////////////////////////////
// LICENSE
//////////////////////////////////////////////////

import '../models/license_status.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/activation_service.dart';
import '../services/device_fingerprint_service.dart';
import '../services/license_service.dart';

//////////////////////////////////////////////////
// CONFIG
//////////////////////////////////////////////////

import '../utils/license_config.dart';

class ActivationScreen
    extends StatefulWidget {
  const ActivationScreen({
    super.key,
  });

  @override
  State<ActivationScreen>
      createState() =>
          _ActivationScreenState();
}

class _ActivationScreenState
    extends State<ActivationScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      licenseController =
          TextEditingController();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  String deviceId = '';

  LicenseStatus currentStatus =
      LicenseStatus.expired;

  bool isLoading = true;

  bool isActivating = false;

  int remainingDays = 0;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    initializeLicense();
  }

  //////////////////////////////////////////////////
  // INITIALIZE LICENSE
  //////////////////////////////////////////////////

  Future<void>
      initializeLicense() async {
    try {
      //////////////////////////////////////////////////
      // DEVICE FINGERPRINT
      //////////////////////////////////////////////////

      final fingerprint =
          await DeviceFingerprintService
              .getDeviceFingerprint();

      //////////////////////////////////////////////////
      // INITIALIZE TRIAL
      //////////////////////////////////////////////////

      await LicenseService
          .initializeTrialLicense(
        deviceId:
            fingerprint,
      );

      //////////////////////////////////////////////////
      // STATUS
      //////////////////////////////////////////////////

      final status =
          await LicenseService
              .getCurrentStatus();

      //////////////////////////////////////////////////
      // REMAINING DAYS
      //////////////////////////////////////////////////

      final days =
          await LicenseService
              .getRemainingTrialDays();

      //////////////////////////////////////////////////
      // UPDATE UI
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

      setState(() {
        deviceId =
            fingerprint;

        currentStatus =
            status;

        remainingDays =
            days;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Activation init error: $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      showMessage(
        'Failed to initialize license',
      );
    }
  }

  //////////////////////////////////////////////////
  // PREMIUM CHECK
  //////////////////////////////////////////////////

  bool get isPremium {
    return currentStatus ==
        LicenseStatus.premium;
  }

  //////////////////////////////////////////////////
  // STATUS TEXT
  //////////////////////////////////////////////////

  String getStatusText() {
    switch (currentStatus) {
      case LicenseStatus.trial:
        return 'TRIAL VERSION';

      case LicenseStatus.freemium:
        return 'FREEMIUM VERSION';

      case LicenseStatus.premium:
        return 'PREMIUM VERSION';

      case LicenseStatus.expired:
        return 'LICENSE EXPIRED';
    }
  }

  //////////////////////////////////////////////////
  // STATUS COLOR
  //////////////////////////////////////////////////

  Color getStatusColor() {
    switch (currentStatus) {
      case LicenseStatus.trial:
        return Colors.orange;

      case LicenseStatus.freemium:
        return Colors.deepPurple;

      case LicenseStatus.premium:
        return Colors.green;

      case LicenseStatus.expired:
        return Colors.red;
    }
  }

  //////////////////////////////////////////////////
  // ACTIVATE LICENSE
  //////////////////////////////////////////////////

  Future<void>
      activateLicense() async {
    //////////////////////////////////////////////////
    // KEY
    //////////////////////////////////////////////////

    final enteredKey =
        licenseController.text
            .trim();

    //////////////////////////////////////////////////
    // EMPTY
    //////////////////////////////////////////////////

    if (enteredKey.isEmpty) {
      showMessage(
        'Please enter license key',
      );

      return;
    }

    //////////////////////////////////////////////////
    // LOADING
    //////////////////////////////////////////////////

    setState(() {
      isActivating = true;
    });

    try {
      //////////////////////////////////////////////////
      // ACTIVATE
      //////////////////////////////////////////////////

      final success =
          await ActivationService
              .activatePremium(
        enteredKey:
            enteredKey,

        deviceId:
            deviceId,
      );

      //////////////////////////////////////////////////
      // NOT MOUNTED
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

      //////////////////////////////////////////////////
      // SUCCESS
      //////////////////////////////////////////////////

      if (success) {
        //////////////////////////////////////////////////
        // STATUS
        //////////////////////////////////////////////////

        final updatedStatus =
            await LicenseService
                .getCurrentStatus();

        //////////////////////////////////////////////////
        // UPDATE UI
        //////////////////////////////////////////////////

        setState(() {
          currentStatus =
              updatedStatus;
        });

        //////////////////////////////////////////////////
        // CLEAR FIELD
        //////////////////////////////////////////////////

        licenseController.clear();

        //////////////////////////////////////////////////
        // SUCCESS MESSAGE
        //////////////////////////////////////////////////

        showMessage(
          'Premium activated successfully',
        );

        //////////////////////////////////////////////////
        // WAIT
        //////////////////////////////////////////////////

        await Future.delayed(
          const Duration(
            milliseconds: 700,
          ),
        );

        //////////////////////////////////////////////////
        // OPEN DASHBOARD
        //////////////////////////////////////////////////

        if (!mounted) {
          return;
        }

        Navigator.pushAndRemoveUntil(
          context,

          MaterialPageRoute(
            builder:
                (_) =>
                    const DashboardScreen(),
          ),

          (route) => false,
        );

        return;
      }

      //////////////////////////////////////////////////
      // INVALID
      //////////////////////////////////////////////////

      showMessage(
        'Invalid license key',
      );
    } catch (e) {
      debugPrint(
        'Activation error: $e',
      );

      showMessage(
        'Activation failed',
      );
    } finally {
      if (mounted) {
        setState(() {
          isActivating = false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // COPY DEVICE ID
  //////////////////////////////////////////////////

  Future<void>
      copyDeviceId() async {
    await Clipboard.setData(
      ClipboardData(
        text: deviceId,
      ),
    );

    if (!mounted) {
      return;
    }

    showMessage(
      'Device ID copied',
    );
  }

  //////////////////////////////////////////////////
  // WHATSAPP SUPPORT
  //////////////////////////////////////////////////

  Future<void>
      contactWhatsAppSupport() async {
    try {
      //////////////////////////////////////////////////
      // MESSAGE
      //////////////////////////////////////////////////

      final message = '''
Hello Gilbatech POS Support,

I want to upgrade to Premium License.

━━━━━━━━━━━━━━━━━━
DEVICE ID
━━━━━━━━━━━━━━━━━━

$deviceId

━━━━━━━━━━━━━━━━━━
APP
━━━━━━━━━━━━━━━━━━

Gilbatech POS V1
''';

      //////////////////////////////////////////////////
      // APP URL
      //////////////////////////////////////////////////

      final appUrl =
          Uri.parse(
        'whatsapp://send?phone=254792790015&text=${Uri.encodeComponent(message)}',
      );

      //////////////////////////////////////////////////
      // WEB URL
      //////////////////////////////////////////////////

      final webUrl =
          Uri.parse(
        'https://wa.me/254792790015?text=${Uri.encodeComponent(message)}',
      );

      //////////////////////////////////////////////////
      // OPEN APP
      //////////////////////////////////////////////////

      if (await canLaunchUrl(
        appUrl,
      )) {
        await launchUrl(
          appUrl,

          mode:
              LaunchMode
                  .externalApplication,
        );

        return;
      }

      //////////////////////////////////////////////////
      // OPEN WEB
      //////////////////////////////////////////////////

      await launchUrl(
        webUrl,

        mode:
            LaunchMode
                .externalApplication,
      );
    } catch (e) {
      debugPrint(
        'WhatsApp support error: $e',
      );

      showMessage(
        'Unable to open WhatsApp',
      );
    }
  }

  //////////////////////////////////////////////////
  // MESSAGE
  //////////////////////////////////////////////////

  void showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        behavior:
            SnackBarBehavior
                .floating,

        content: Text(
          message,
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    licenseController.dispose();

    super.dispose();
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
          const Color(
        0xFFF4F6FA,
      ),

      //////////////////////////////////////////////////
      // BODY
      //////////////////////////////////////////////////

      body: SafeArea(
        child:
            isLoading
                ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
                : Center(
                  child:
                      SingleChildScrollView(
                    padding:
                        const EdgeInsets.all(
                      20,
                    ),

                    child: Container(
                      constraints:
                          const BoxConstraints(
                        maxWidth: 450,
                      ),

                      decoration:
                          BoxDecoration(
                        color:
                            Colors.white,

                        borderRadius:
                            BorderRadius.circular(
                          34,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors
                                .black
                                .withValues(alpha:
                              0.08,
                            ),

                            blurRadius:
                                25,

                            offset:
                                const Offset(
                              0,
                              10,
                            ),
                          ),
                        ],
                      ),

                      child: Column(
                        children: [
                          //////////////////////////////////////////////////
                          // HEADER
                          //////////////////////////////////////////////////

                          Container(
                            width:
                                double.infinity,

                            padding:
                                const EdgeInsets.symmetric(
                              horizontal:
                                  24,

                              vertical:
                                  40,
                            ),

                            decoration:
                                const BoxDecoration(
                              color: Color(
                                0xFF0D5ACF,
                              ),

                              borderRadius:
                                  BorderRadius.only(
                                bottomLeft:
                                    Radius.circular(
                                  50,
                                ),

                                bottomRight:
                                    Radius.circular(
                                  50,
                                ),
                              ),
                            ),

                            child: Column(
                              children: [
                                //////////////////////////////////////////////////
                                // LOGO
                                //////////////////////////////////////////////////

                                Container(
                                  width:
                                      120,

                                  height:
                                      120,

                                  decoration:
                                      const BoxDecoration(
                                    color:
                                        Colors
                                            .white,

                                    shape:
                                        BoxShape
                                            .circle,
                                  ),

                                  child:
                                      const Icon(
                                    Icons
                                        .storefront,

                                    size: 60,

                                    color:
                                        Color(
                                      0xFF0D5ACF,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 24,
                                ),

                                //////////////////////////////////////////////////
                                // TITLE
                                //////////////////////////////////////////////////

                                const Text(
                                  'Gilbatech POS',

                                  style:
                                      TextStyle(
                                    color:
                                        Colors
                                            .white,

                                    fontSize:
                                        34,

                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),

                                const SizedBox(
                                  height: 12,
                                ),

                                //////////////////////////////////////////////////
                                // STATUS
                                //////////////////////////////////////////////////

                                Text(
                                  getStatusText(),

                                  style:
                                      TextStyle(
                                    color:
                                        getStatusColor(),

                                    fontSize:
                                        20,

                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),

                                const SizedBox(
                                  height: 10,
                                ),

                                //////////////////////////////////////////////////
                                // TRIAL STATUS
                                //////////////////////////////////////////////////

                                Text(
                                  isPremium
                                      ? 'Premium License Active'
                                      : 'Trial Remaining: $remainingDays Days',

                                  style:
                                      const TextStyle(
                                    color:
                                        Colors
                                            .white70,

                                    fontSize:
                                        15,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          //////////////////////////////////////////////////
                          // CONTENT
                          //////////////////////////////////////////////////

                          Padding(
                            padding:
                                const EdgeInsets.all(
                              24,
                            ),

                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [
                                //////////////////////////////////////////////////
                                // DEVICE TITLE
                                //////////////////////////////////////////////////

                                const Text(
                                  'Device ID',

                                  style:
                                      TextStyle(
                                    fontSize:
                                        16,

                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),

                                const SizedBox(
                                  height: 10,
                                ),

                                //////////////////////////////////////////////////
                                // DEVICE BOX
                                //////////////////////////////////////////////////

                                Container(
                                  width:
                                      double.infinity,

                                  padding:
                                      const EdgeInsets.all(
                                    16,
                                  ),

                                  decoration:
                                      BoxDecoration(
                                    color:
                                        Colors
                                            .grey
                                            .shade100,

                                    borderRadius:
                                        BorderRadius.circular(
                                      18,
                                    ),
                                  ),

                                  child: Row(
                                    children: [
                                      Expanded(
                                        child:
                                            SelectableText(
                                          deviceId,

                                          style:
                                              const TextStyle(
                                            fontSize:
                                                11,

                                            fontFamily:
                                                'monospace',

                                            color:
                                                Colors.black87,
                                          ),
                                        ),
                                      ),

                                      IconButton(
                                        onPressed:
                                            copyDeviceId,

                                        icon:
                                            const Icon(
                                          Icons
                                              .copy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(
                                  height: 28,
                                ),

                                //////////////////////////////////////////////////
                                // LICENSE FIELD
                                //////////////////////////////////////////////////

                                TextField(
                                  controller:
                                      licenseController,

                                  enabled:
                                      !isPremium,

                                  decoration:
                                      InputDecoration(
                                    hintText:
                                        'Enter License Key',

                                    filled:
                                        true,

                                    fillColor:
                                        Colors
                                            .grey
                                            .shade100,

                                    prefixIcon:
                                        const Icon(
                                      Icons.key,
                                    ),

                                    border:
                                        OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(
                                        18,
                                      ),

                                      borderSide:
                                          BorderSide.none,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 30,
                                ),

                                //////////////////////////////////////////////////
                                // BUTTON
                                //////////////////////////////////////////////////

                                SizedBox(
                                  width:
                                      double.infinity,

                                  height:
                                      58,

                                  child:
                                      ElevatedButton(
                                    onPressed:
                                        isActivating ||
                                                isPremium
                                            ? null
                                            : activateLicense,

                                    style:
                                        ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(
                                        0xFF0D5ACF,
                                      ),

                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(
                                          20,
                                        ),
                                      ),
                                    ),

                                    child:
                                        isActivating
                                            ? const SizedBox(
                                              width:
                                                  24,

                                              height:
                                                  24,

                                              child:
                                                  CircularProgressIndicator(
                                                color:
                                                    Colors.white,

                                                strokeWidth:
                                                    3,
                                              ),
                                            )
                                            : Text(
                                              isPremium
                                                  ? 'Premium Activated'
                                                  : 'Upgrade to Premium',

                                              style:
                                                  const TextStyle(
                                                color:
                                                    Colors.white,

                                                fontSize:
                                                    18,

                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                            ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 24,
                                ),

                                //////////////////////////////////////////////////
                                // WHATSAPP
                                //////////////////////////////////////////////////

                                Center(
                                  child:
                                      TextButton.icon(
                                    onPressed:
                                        contactWhatsAppSupport,

                                    icon:
                                        const Icon(
                                      Icons.chat,

                                      color:
                                          Colors.green,
                                    ),

                                    label:
                                        const Text(
                                      'WhatsApp Support',

                                      style:
                                          TextStyle(
                                        color:
                                            Colors.green,

                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 16,
                                ),

                                //////////////////////////////////////////////////
                                // TAGLINE
                                //////////////////////////////////////////////////

                                Center(
                                  child: Text(
                                    'Offline-First Secure POS for African Businesses',

                                    textAlign:
                                        TextAlign
                                            .center,

                                    style:
                                        TextStyle(
                                      color:
                                          Colors
                                              .grey
                                              .shade600,

                                      fontSize:
                                          12,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 24,
                                ),

                                //////////////////////////////////////////////////
                                // FOOTER
                                //////////////////////////////////////////////////

                                Center(
                                  child: Column(
                                    children: [
                                      Text(
                                        '${LicenseConfig.trialDays} Days Full Trial',

                                        style:
                                            TextStyle(
                                          color:
                                              Colors
                                                  .grey
                                                  .shade700,
                                        ),
                                      ),

                                      const SizedBox(
                                        height: 6,
                                      ),

                                      Text(
                                        'Freemium Limit: ${LicenseConfig.freemiumProductLimit} Products',

                                        style:
                                            TextStyle(
                                          color:
                                              Colors
                                                  .grey
                                                  .shade600,

                                          fontSize:
                                              13,
                                        ),
                                      ),

                                      const SizedBox(
                                        height: 12,
                                      ),

                                      Text(
                                        'Gilbatech POS V1.0',

                                        style:
                                            TextStyle(
                                          color:
                                              Colors
                                                  .grey
                                                  .shade500,

                                          fontSize:
                                              12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
      ),
    );
  }
}