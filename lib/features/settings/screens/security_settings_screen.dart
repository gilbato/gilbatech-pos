import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';
import '../services/settings_service.dart';

class SecuritySettingsScreen
    extends StatefulWidget {

  const SecuritySettingsScreen({
    super.key,
  });

  @override
  State<SecuritySettingsScreen>
      createState() =>
          _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState
    extends State<SecuritySettingsScreen> {

  //////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////

  bool biometricEnabled =
      false;

  bool pinLoginEnabled =
      false;

  bool autoLogoutEnabled =
      false;

  bool isSaving =
      false;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadSecuritySettings();
  }

  //////////////////////////////////////////////////
  // LOAD SETTINGS
  //////////////////////////////////////////////////

  Future<void>
      loadSecuritySettings() async {

    try {

      final settings =
          await SettingsService
              .getBusinessSettings();

      if(!mounted){
        return;
      }

      setState(() {

        biometricEnabled =
            settings[
                'biometricEnabled'
            ] ??
            false;

        pinLoginEnabled =
            settings[
                'pinLoginEnabled'
            ] ??
            false;

        autoLogoutEnabled =
            settings[
                'autoLogoutEnabled'
            ] ??
            false;

      });

    } catch(e){

      debugPrint(
        'Load security error: $e',
      );

    }

  }

  //////////////////////////////////////////////////
  // SAVE SETTINGS
  //////////////////////////////////////////////////

  Future<void>
      saveSecuritySettings() async {

    setState(() {

      isSaving =
          true;

    });

    try{

      await SettingsService
          .saveSecuritySettings(

        biometricEnabled:
            biometricEnabled,

        pinLoginEnabled:
            pinLoginEnabled,

        autoLogoutEnabled:
            autoLogoutEnabled,

      );

      if(!mounted){
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        const SnackBar(

          content: Text(
            'Security settings updated',
          ),

        ),

      );

      Navigator.pop(
        context,
        true,
      );

    } catch(e){

      debugPrint(
        'Save security error: $e',
      );

    }

    if(!mounted){
      return;
    }

    setState(() {

      isSaving =
          false;

    });

  }

  //////////////////////////////////////////////////
  // SWITCH TILE
  //////////////////////////////////////////////////

  Widget buildSwitchTile({

    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool>
        onChanged,

  }) {

    return Row(

      children:[

        Container(

          width:60,
          height:60,

          decoration:
              BoxDecoration(

            color:
                AppColors.primary
                    .withValues(
              alpha:0.08,
            ),

            borderRadius:
                BorderRadius.circular(
              18,
            ),

          ),

          child: Icon(

            icon,

            color:
                AppColors.primary,

          ),

        ),

        const SizedBox(
          width:16,
        ),

        Expanded(

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children:[

              Text(

                title,

                style:
                    const TextStyle(

                  fontSize:16,

                  fontWeight:
                      FontWeight.bold,

                ),

              ),

              const SizedBox(
                height:4,
              ),

              Text(

                subtitle,

                style: TextStyle(

                  color:
                      AppColors
                          .textSecondary,

                ),

              ),

            ],

          ),

        ),

        Switch(

          value:
              value,

          activeThumbColor:
              AppColors.primary,

          onChanged:
              onChanged,

        ),

      ],

    );

  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
      BuildContext context
      ) {

    return Scaffold(

      backgroundColor:
          AppColors.background,

      appBar: AppBar(

        centerTitle:true,

        backgroundColor:
            AppColors.primary,

        title:
            const Text(
          'Security Settings',
        ),

      ),

      body:
          SingleChildScrollView(

        padding:
            const EdgeInsets.all(
          20,
        ),

        child: Column(

          children:[

            Container(

              padding:
                  const EdgeInsets.all(
                24,
              ),

              decoration:
                  BoxDecoration(

                color:
                    Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  30,
                ),

              ),

              child: Column(

                children:[

                  buildSwitchTile(

                    title:
                        'Biometric Login',

                    subtitle:
                        'Enable fingerprint access',

                    icon:
                        Icons.fingerprint,

                    value:
                        biometricEnabled,

                    onChanged:
                        (value){

                      setState(() {

                        biometricEnabled =
                            value;

                      });

                    },

                  ),

                  const Divider(),

                  buildSwitchTile(

                    title:
                        'PIN Login',

                    subtitle:
                        'Allow PIN authentication',

                    icon:
                        Icons.pin,

                    value:
                        pinLoginEnabled,

                    onChanged:
                        (value){

                      setState(() {

                        pinLoginEnabled =
                            value;

                      });

                    },

                  ),

                  const Divider(),

                  buildSwitchTile(

                    title:
                        'Auto Logout',

                    subtitle:
                        'Logout inactive users',

                    icon:
                        Icons.timer_off,

                    value:
                        autoLogoutEnabled,

                    onChanged:
                        (value){

                      setState(() {

                        autoLogoutEnabled =
                            value;

                      });

                    },

                  ),

                ],

              ),

            ),

            const SizedBox(
              height:30,
            ),

            SizedBox(

              width:
                  double.infinity,

              height:60,

              child:
                  ElevatedButton.icon(

                onPressed:
                    isSaving
                    ? null
                    : saveSecuritySettings,

                icon:
                    isSaving
                    ? const SizedBox(

                  width:20,
                  height:20,

                  child:
                  CircularProgressIndicator(
                    color:
                    Colors.white,
                  ),

                )
                    : const Icon(
                  Icons.save,
                ),

                label: Text(

                  isSaving
                      ? 'SAVING...'
                      : 'SAVE SETTINGS',

                ),

                style:
                    ElevatedButton.styleFrom(

                  backgroundColor:
                      AppColors.primary,

                  foregroundColor:
                      Colors.white,

                  shape:
                      RoundedRectangleBorder(

                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),

                  ),

                ),

              ),

            ),

          ],

        ),

      ),

    );

  }

}