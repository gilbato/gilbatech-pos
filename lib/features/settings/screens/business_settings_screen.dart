
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../services/settings_service.dart';

class BusinessSettingsScreen extends StatefulWidget {
  const BusinessSettingsScreen({
    super.key,
  });

  @override
  State<BusinessSettingsScreen> createState() =>
      _BusinessSettingsScreenState();
}

class _BusinessSettingsScreenState
    extends State<BusinessSettingsScreen> {
 //////////////////////////////////////////////////
// CONTROLLERS
//////////////////////////////////////////////////

// BUSINESS

final shopNameController =
TextEditingController();

final ownerNameController =
TextEditingController();

final addressController =
TextEditingController();

final phoneController =
TextEditingController();

final emailController =
TextEditingController();

final taxController =
TextEditingController();

final vatController =
TextEditingController();

final licenseController =
TextEditingController();

final websiteController =
TextEditingController();

final sloganController =
TextEditingController();

//////////////////////////////////////////////////
// RECEIPT
//////////////////////////////////////////////////

final receiptHeaderController =
TextEditingController(
text: 'SALES RECEIPT',
);

final footerController =
TextEditingController(
text:
'Thank you for shopping with us',
);

final qrController =
TextEditingController();

//////////////////////////////////////////////////
// TAX
//////////////////////////////////////////////////

final taxPercentageController =
TextEditingController(
text: '18',
);

//////////////////////////////////////////////////
// DISCOUNT
//////////////////////////////////////////////////

final maxDiscountController =
TextEditingController(
text: '30',
);

//////////////////////////////////////////////////
// OPTIONAL SECURITY
//////////////////////////////////////////////////

final managerPinController =
TextEditingController();

//////////////////////////////////////////////////
// SEARCH / FILTER
//////////////////////////////////////////////////

final searchController =
TextEditingController();

  //////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

//////////////////////////////////////////////////
// TAX
//////////////////////////////////////////////////

bool enableTax = true;

//////////////////////////////////////////////////
// DISCOUNT
//////////////////////////////////////////////////

bool enableDiscount = true;

bool requireManagerDiscountApproval =
true;

//////////////////////////////////////////////////
// RECEIPT
//////////////////////////////////////////////////

bool showLogoOnReceipt = true;

//////////////////////////////////////////////////
// UI STATE
//////////////////////////////////////////////////

bool isLoading = true;

bool isSaving = false;

//////////////////////////////////////////////////
// MEDIA
//////////////////////////////////////////////////

String logoPath = '';

//////////////////////////////////////////////////
// OPTIONAL SECURITY
//////////////////////////////////////////////////

bool managerPinChanged = false;

//////////////////////////////////////////////////
// VALIDATION
//////////////////////////////////////////////////

bool hasUnsavedChanges = false;


  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    _loadSettings();
  }

  //////////////////////////////////////////////////
// LOAD SETTINGS
//////////////////////////////////////////////////

Future<void> _loadSettings() async {
try {
final settings =
await SettingsService
.getBusinessSettings();


if (!mounted) return;

//////////////////////////////////////////////////
// BUSINESS
//////////////////////////////////////////////////

shopNameController.text =
    settings['shopName']?.toString() ??
    '';

ownerNameController.text =
    settings['ownerName']?.toString() ??
    '';

addressController.text =
    settings['address']?.toString() ??
    '';

phoneController.text =
    settings['phone']?.toString() ??
    '';

emailController.text =
    settings['email']?.toString() ??
    '';

taxController.text =
    settings['taxNumber']?.toString() ??
    '';

vatController.text =
    settings['vatNumber']?.toString() ??
    '';

licenseController.text =
    settings['licenseNumber']
            ?.toString() ??
        '';

websiteController.text =
    settings['website']?.toString() ??
    '';

sloganController.text =
    settings['companySlogan']
            ?.toString() ??
        '';

//////////////////////////////////////////////////
// RECEIPT
//////////////////////////////////////////////////

receiptHeaderController.text =
    settings['receiptHeader']
            ?.toString() ??
        'SALES RECEIPT';

footerController.text =
    settings['receiptFooter']
            ?.toString() ??
        'Thank you for shopping with us';

qrController.text =
    settings['qrVerificationUrl']
            ?.toString() ??
        '';

//////////////////////////////////////////////////
// TAX
//////////////////////////////////////////////////

enableTax =
    settings['enableTax'] ??
    true;

taxPercentageController.text =
    settings['taxPercentage']
            ?.toString() ??
        '18';

//////////////////////////////////////////////////
// DISCOUNT
//////////////////////////////////////////////////

enableDiscount =
    settings['discountEnabled'] ??
    true;

requireManagerDiscountApproval =
    settings[
            'requireManagerDiscountApproval'] ??
        true;

maxDiscountController.text =
    settings['maxDiscountPercentage']
            ?.toString() ??
        '30';

//////////////////////////////////////////////////
// RECEIPT OPTIONS
//////////////////////////////////////////////////

showLogoOnReceipt =
    settings['showLogoOnReceipt'] ??
    true;

logoPath =
    settings['logoPath']
            ?.toString() ??
        '';

//////////////////////////////////////////////////
// COMPLETE
//////////////////////////////////////////////////

setState(() {
  isLoading = false;
});


} catch (e, stackTrace) {
debugPrint(
'Settings Load Error: $e',
);


debugPrint(
  stackTrace.toString(),
);

if (!mounted) return;

setState(() {
  isLoading = false;
});

ScaffoldMessenger.of(context)
    .showSnackBar(
  SnackBar(
    content: Text(
      'Failed to load settings: $e',
    ),
  ),
);


}
}


  //////////////////////////////////////////////////
  // PICK LOGO
  //////////////////////////////////////////////////

  Future<void> _pickLogo() async {
    try {
      final picker = ImagePicker();

      final image =
          await picker.pickImage(
        source:
            ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() {
        logoPath = image.path;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  //////////////////////////////////////////////////
  // SAVE
  //////////////////////////////////////////////////

  Future<void> _save() async {
    if (shopNameController.text
        .trim()
        .isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text('Shop name is required'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await SettingsService
          .saveBusinessSettings(
        shopName:
            shopNameController.text,
        ownerName:
            ownerNameController.text,
        address:
            addressController.text,
        phone:
            phoneController.text,
        email:
            emailController.text,
        taxNumber:
            taxController.text,
        vatNumber:
            vatController.text,
        licenseNumber:
            licenseController.text,
        website:
            websiteController.text,
        companySlogan:
            sloganController.text,
        receiptHeader:
            receiptHeaderController.text,
        receiptFooter:
            footerController.text,
        qrVerificationUrl:
            qrController.text,
        taxPercentage:
            double.tryParse(
                  taxPercentageController
                      .text,
                ) ??
                18.0,
        enableTax: enableTax,
        showLogoOnReceipt:
            showLogoOnReceipt,
        logoPath: logoPath,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text('Settings saved'),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    if (isLoading) {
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
          'Business Settings',
        ),
        backgroundColor:
            AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildLogoCard(),
            _buildBusinessCard(),
            _buildReceiptCard(),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // LOGO CARD
  //////////////////////////////////////////////////

  Widget _buildLogoCard() {
    return _card(
      child: Column(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration:
                BoxDecoration(
              shape:
                  BoxShape.circle,
              color: AppColors.primary
                  .withValues(
                alpha: 0.10,
              ),
            ),
            child: ClipOval(
              child: logoPath.isEmpty
                  ? const Icon(
                      Icons.store,
                      size: 60,
                      color:
                          AppColors.primary,
                    )
                  : Image.file(
                      File(
                        logoPath,
                      ),
                      fit:
                          BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          SizedBox(
            width:
                double.infinity,
            height: 55,
            child:
                ElevatedButton.icon(
              onPressed:
                  _pickLogo,
              icon: const Icon(
                Icons.image,
              ),
              label: const Text(
                'CHANGE LOGO',
              ),
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUSINESS CARD
  //////////////////////////////////////////////////

  Widget _buildBusinessCard() {
    return _card(
      child: Column(
        children: [
          _field(
            shopNameController,
            'Shop Name',
            Icons.store,
          ),
          _field(
            ownerNameController,
            'Owner Name',
            Icons.person,
          ),
          _field(
            addressController,
            'Address',
            Icons.location_on,
          ),
          _field(
            phoneController,
            'Phone',
            Icons.phone,
          ),
          _field(
            emailController,
            'Email',
            Icons.email,
          ),
          _field(
            taxController,
            'TIN Number',
            Icons.receipt,
          ),
          _field(
            vatController,
            'VAT Number',
            Icons.receipt_long,
          ),
          _field(
            licenseController,
            'License Number',
            Icons.verified,
          ),
          _field(
            websiteController,
            'Website',
            Icons.language,
          ),
          _field(
            sloganController,
            'Company Slogan',
            Icons.campaign,
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // RECEIPT CARD
  //////////////////////////////////////////////////

  Widget _buildReceiptCard() {
  return _card(
    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        const Text(
          'Receipt & Sales Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        _field(
          receiptHeaderController,
          'Receipt Header',
          Icons.receipt,
        ),

        _field(
          footerController,
          'Receipt Footer',
          Icons.message,
        ),

        _field(
          qrController,
          'QR Verification URL',
          Icons.qr_code,
        ),

        const Divider(),

        _field(
          taxPercentageController,
          'Tax Percentage (%)',
          Icons.percent,
        ),

        SwitchListTile(
          value: enableTax,
          title:
              const Text(
            'Enable Tax',
          ),
          onChanged: (value) {
            setState(() {
              enableTax = value;
            });
          },
        ),

        const Divider(),

        SwitchListTile(
          value: enableDiscount,
          title:
              const Text(
            'Enable Discounts',
          ),
          onChanged: (value) {
            setState(() {
              enableDiscount = value;
            });
          },
        ),

        SwitchListTile(
          value:
              requireManagerDiscountApproval,
          title:
              const Text(
            'Require Manager Approval',
          ),
          onChanged: (value) {
            setState(() {
              requireManagerDiscountApproval =
                  value;
            });
          },
        ),

        _field(
          maxDiscountController,
          'Maximum Discount (%)',
          Icons.discount,
        ),

        const Divider(),

        SwitchListTile(
          value:
              showLogoOnReceipt,
          title:
              const Text(
            'Show Logo On Receipt',
          ),
          onChanged: (value) {
            setState(() {
              showLogoOnReceipt =
                  value;
            });
          },
        ),
      ],
    ),
  );
}

  //////////////////////////////////////////////////
// SAVE BUTTON
//////////////////////////////////////////////////

Widget _buildSaveButton() {
return SizedBox(
width: double.infinity,
height: 60,
child: ElevatedButton(
onPressed: isSaving
? null
: _save,
style: ElevatedButton.styleFrom(
backgroundColor:
AppColors.primary,
foregroundColor:
Colors.white,
elevation: 4,
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(
18,
),
),
),
child: AnimatedSwitcher(
duration:
const Duration(
milliseconds: 250,
),
child: isSaving
? Row(
key:
const ValueKey(
'loading',
),
mainAxisAlignment:
MainAxisAlignment
.center,
children: const [
SizedBox(
width: 20,
height: 20,
child:
CircularProgressIndicator(
strokeWidth: 2.5,
color:
Colors.white,
),
),
SizedBox(
width: 12,
),
Text(
'Saving Settings...',
style: TextStyle(
fontSize: 16,
fontWeight:
FontWeight.w600,
),
),
],
)
: Row(
key:
const ValueKey(
'save',
),
mainAxisAlignment:
MainAxisAlignment
.center,
children: const [
Icon(
Icons.save_rounded,
size: 22,
),
SizedBox(
width: 10,
),
Text(
'SAVE SETTINGS',
style: TextStyle(
fontSize: 16,
fontWeight:
FontWeight.bold,
letterSpacing:
0.5,
),
),
],
),
),
),
);
}


  //////////////////////////////////////////////////
  // HELPERS
  //////////////////////////////////////////////////

  Widget _card({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin:
          const EdgeInsets.only(
        bottom: 20,
      ),
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(
              alpha: 0.05,
            ),
            blurRadius: 10,
            offset:
                const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 16,
      ),
      child: TextField(
        controller: controller,
        decoration:
            InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            icon,
            color:
                AppColors.primary,
          ),
          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              18,
            ),
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    shopNameController.dispose();
    ownerNameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    emailController.dispose();
    taxController.dispose();
    vatController.dispose();
    licenseController.dispose();
    websiteController.dispose();
    sloganController.dispose();
    receiptHeaderController.dispose();
    footerController.dispose();
    qrController.dispose();
    taxPercentageController.dispose();

    super.dispose();
    maxDiscountController.dispose();
  }
}

