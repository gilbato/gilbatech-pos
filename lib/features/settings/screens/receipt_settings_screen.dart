import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';
import '../services/settings_service.dart';

class ReceiptSettingsScreen
    extends StatefulWidget {
  const ReceiptSettingsScreen({
    super.key,
  });

  @override
  State<ReceiptSettingsScreen>
      createState() =>
          _ReceiptSettingsScreenState();
}

class _ReceiptSettingsScreenState
    extends State<ReceiptSettingsScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final footerController =
      TextEditingController();

  final headerController =
      TextEditingController();

  //////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////

  bool showLogo = true;

  bool showTax = true;

  bool showPhone = true;

  bool showEmail = true;

  bool autoPrint = false;

  bool isSaving = false;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadReceiptSettings();
  }

  //////////////////////////////////////////////////
  // LOAD SETTINGS
  //////////////////////////////////////////////////

  Future<void>
      loadReceiptSettings() async {
    try {
      final settings =
          await SettingsService
              .getBusinessSettings();

      setState(() {
        footerController.text =
            settings[
                    'receiptFooter'] ??
                '';

        headerController.text =
            settings[
                    'receiptHeader'] ??
                'THANK YOU';

        showLogo =
            settings[
                    'showLogoOnReceipt'] ??
                true;

        showTax =
            settings['enableTax'] ??
                true;

        showPhone =
            settings['showPhone'] ??
                true;

        showEmail =
            settings['showEmail'] ??
                true;

        autoPrint =
            settings['autoPrint'] ??
                false;
      });
    } catch (e) {
      debugPrint(
        'Receipt load error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // SAVE SETTINGS
  //////////////////////////////////////////////////

  Future<void>
      saveReceiptSettings() async {
    setState(() {
      isSaving = true;
    });

    try {
      //////////////////////////////////////////////////
      // SAVE COMMON SETTINGS
      //////////////////////////////////////////////////

      await SettingsService
          .saveBusinessSettings(
        shopName: '',
        ownerName: '',
        address: '',
        phone: '',
        email: '',
        taxNumber: '',
        receiptFooter:
            footerController.text
                .trim(),
        enableTax: showTax,
        showLogoOnReceipt:
            showLogo,
      );

      //////////////////////////////////////////////////
      // EXTRA SETTINGS
      //////////////////////////////////////////////////

      await SettingsService
          .saveValue(
        key: 'receiptHeader',
        value:
            headerController.text
                .trim(),
      );

      await SettingsService
          .saveValue(
        key: 'showPhone',
        value: showPhone,
      );

      await SettingsService
          .saveValue(
        key: 'showEmail',
        value: showEmail,
      );

      await SettingsService
          .saveValue(
        key: 'autoPrint',
        value: autoPrint,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Receipt settings saved successfully',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      debugPrint(
        'Receipt save error: $e',
      );
    }

    setState(() {
      isSaving = false;
    });
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    footerController.dispose();

    headerController.dispose();

    super.dispose();
  }

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AppColors.background,

      //////////////////////////////////////////////////
      // APP BAR
      //////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,

        centerTitle: true,

        backgroundColor:
            AppColors.primary,

        title: const Text(
          'Receipt Settings',
        ),
      ),

      //////////////////////////////////////////////////
      // BODY
      //////////////////////////////////////////////////

      body: SafeArea(
        child: SingleChildScrollView(
          physics:
              const BouncingScrollPhysics(),

          padding:
              const EdgeInsets.all(20),

          child: Column(
            children: [
              //////////////////////////////////////////////////
              // HEADER
              //////////////////////////////////////////////////

              buildHeaderCard(),

              const SizedBox(height: 20),

              //////////////////////////////////////////////////
              // RECEIPT CARD
              //////////////////////////////////////////////////

              buildReceiptCard(),

              const SizedBox(height: 20),

              //////////////////////////////////////////////////
              // PREVIEW CARD
              //////////////////////////////////////////////////

              buildPreviewCard(),

              const SizedBox(height: 30),

              //////////////////////////////////////////////////
              // SAVE BUTTON
              //////////////////////////////////////////////////

              buildSaveButton(),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // HEADER CARD
  //////////////////////////////////////////////////

  Widget buildHeaderCard() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(alpha:
              0.04,
            ),

            blurRadius: 6,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 120,
            height: 120,

            decoration: BoxDecoration(
              color:
                  AppColors.primary
                      .withValues(alpha:0.08),

              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.receipt_long,

              size: 60,

              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Receipt Configuration',

            style: TextStyle(
              fontSize: 28,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Customize your receipt appearance and printing behavior.',

            textAlign:
                TextAlign.center,

            style: TextStyle(
              color:
                  AppColors.textSecondary,

              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // RECEIPT CARD
  //////////////////////////////////////////////////

  Widget buildReceiptCard() {
    return Container(
      padding:
          const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(alpha:
              0.04,
            ),

            blurRadius: 6,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        children: [
          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          buildTextField(
            controller:
                headerController,

            label:
                'Receipt Header',

            icon:
                Icons.title,
          ),

          //////////////////////////////////////////////////
          // FOOTER
          //////////////////////////////////////////////////

          buildTextField(
            controller:
                footerController,

            label:
                'Receipt Footer',

            icon:
                Icons.message,

            maxLines: 3,
          ),

          //////////////////////////////////////////////////
          // SWITCHES
          //////////////////////////////////////////////////

          buildSwitchTile(
            title:
                'Show Logo',

            subtitle:
                'Display logo on receipts',

            value: showLogo,

            icon: Icons.image,

            onChanged: (value) {
              setState(() {
                showLogo = value;
              });
            },
          ),

          const Divider(height: 30),

          buildSwitchTile(
            title:
                'Show Tax',

            subtitle:
                'Display tax calculations',

            value: showTax,

            icon: Icons.calculate,

            onChanged: (value) {
              setState(() {
                showTax = value;
              });
            },
          ),

          const Divider(height: 30),

          buildSwitchTile(
            title:
                'Show Phone',

            subtitle:
                'Display business phone',

            value: showPhone,

            icon: Icons.phone,

            onChanged: (value) {
              setState(() {
                showPhone = value;
              });
            },
          ),

          const Divider(height: 30),

          buildSwitchTile(
            title:
                'Show Email',

            subtitle:
                'Display business email',

            value: showEmail,

            icon: Icons.email,

            onChanged: (value) {
              setState(() {
                showEmail = value;
              });
            },
          ),

          const Divider(height: 30),

          buildSwitchTile(
            title:
                'Auto Print',

            subtitle:
                'Automatically print receipts',

            value: autoPrint,

            icon: Icons.print,

            onChanged: (value) {
              setState(() {
                autoPrint = value;
              });
            },
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // PREVIEW CARD
  //////////////////////////////////////////////////

  Widget buildPreviewCard() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(alpha:
              0.04,
            ),

            blurRadius: 6,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        children: [
          const Text(
            'RECEIPT PREVIEW',

            style: TextStyle(
              fontWeight:
                  FontWeight.bold,

              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            headerController.text
                    .isEmpty
                ? 'THANK YOU'
                : headerController.text,

            textAlign:
                TextAlign.center,

            style: const TextStyle(
              fontWeight:
                  FontWeight.bold,

              fontSize: 16,
            ),
          ),

          const SizedBox(height: 10),

          const Divider(),

          const SizedBox(height: 10),

          const Text(
            'Item A     10.00',
          ),

          const Text(
            'Item B     20.00',
          ),

          const SizedBox(height: 10),

          const Divider(),

          const SizedBox(height: 10),

          Text(
            footerController.text
                    .isEmpty
                ? 'Thank you for shopping with us'
                : footerController.text,

            textAlign:
                TextAlign.center,

            style: TextStyle(
              color:
                  AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // TEXT FIELD
  //////////////////////////////////////////////////

  Widget buildTextField({
    required TextEditingController
        controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 20,
      ),

      child: TextField(
        controller: controller,

        maxLines: maxLines,

        decoration: InputDecoration(
          labelText: label,

          prefixIcon: Icon(
            icon,
            color:
                AppColors.primary,
          ),

          filled: true,

          fillColor:
              AppColors.primary
                  .withValues(alpha:0.04),

          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              20,
            ),

            borderSide:
                BorderSide.none,
          ),
        ),

        onChanged: (_) {
          setState(() {});
        },
      ),
    );
  }

  //////////////////////////////////////////////////
  // SWITCH TILE
  //////////////////////////////////////////////////

  Widget buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required IconData icon,
    required Function(bool)
        onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,

          decoration: BoxDecoration(
            color:
                AppColors.primary
                    .withValues(alpha:0.08),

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

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [
              Text(
                title,

                style:
                    const TextStyle(
                  fontSize: 17,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,

                style: TextStyle(
                  color: AppColors
                      .textSecondary,
                ),
              ),
            ],
          ),
        ),

        Switch(
          value: value,

          activeThumbColor:
              AppColors.primary,

          onChanged: onChanged,
        ),
      ],
    );
  }

  //////////////////////////////////////////////////
  // SAVE BUTTON
  //////////////////////////////////////////////////

  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,

      child: ElevatedButton.icon(
        onPressed:
            isSaving
                ? null
                : saveReceiptSettings,

        icon:
            isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,

                    child:
                        CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.save,
                  ),

        label: Text(
          isSaving
              ? 'SAVING...'
              : 'SAVE SETTINGS',

          style: const TextStyle(
            fontSize: 18,

            fontWeight:
                FontWeight.bold,
          ),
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
              22,
            ),
          ),
        ),
      ),
    );
  }
}