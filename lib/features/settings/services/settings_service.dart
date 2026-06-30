import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
class SettingsService {
SettingsService._();

//////////////////////////////////////////////////
// BOX
//////////////////////////////////////////////////

static const String boxName =
'business_settings_box';

//////////////////////////////////////////////////
// DEFAULT SETTINGS
//////////////////////////////////////////////////

static const Map<String, dynamic>
defaults = {
//////////////////////////////////////////////////
// BUSINESS
//////////////////////////////////////////////////


'shopName': 'Gilbatech POS',
'ownerName': 'Staff',
'address': '',
'phone': '',
'email': '',
'taxNumber': '',
'vatNumber': '',
'licenseNumber': '',
'website': '',
'companySlogan': '',
'logoPath': '',

//////////////////////////////////////////////////
// RECEIPT
//////////////////////////////////////////////////

'receiptHeader': 'SALES RECEIPT',
'receiptFooter':
    'Thank you for shopping with us',
'qrVerificationUrl': '',
'showLogoOnReceipt': true,

//////////////////////////////////////////////////
// TAX
//////////////////////////////////////////////////

'enableTax': true,
'taxPercentage': 18.0,

//////////////////////////////////////////////////
// DISCOUNT
//////////////////////////////////////////////////

'discountEnabled': true,

'requireManagerDiscountApproval':
    true,

'maxDiscountPercentage': 30.0,

//////////////////////////////////////////////////
// SECURITY
//////////////////////////////////////////////////

'fingerprint': false,
'biometricEnabled': false,
'pinLoginEnabled': false,
'autoLogoutEnabled': false,
'managerPin': '1234',

//////////////////////////////////////////////////
// CURRENCY
//////////////////////////////////////////////////

'currencyName':
    'Tanzanian Shilling',

'currencyCode': 'TZS',

'currencySymbol': 'TSh',


};

//////////////////////////////////////////////////
// OPEN BOX
//////////////////////////////////////////////////

static Future<Box<dynamic>>
_openBox() async {
if (!Hive.isBoxOpen(boxName)) {
return await Hive.openBox(
boxName,
);
}


return Hive.box(boxName);


}

//////////////////////////////////////////////////
// INITIALIZE
//////////////////////////////////////////////////

static Future<void>
initializeDefaultSettings() async {
final box = await _openBox();


for (final item
    in defaults.entries) {
  if (!box.containsKey(
    item.key,
  )) {
    await box.put(
      item.key,
      item.value,
    );
  }
}

await box.flush();


}

//////////////////////////////////////////////////
// SAVE MULTIPLE
//////////////////////////////////////////////////

static Future<void> saveSettings(
Map<String, dynamic> data,
) async {
final box = await _openBox();


await box.putAll(data);

await box.flush();


}

//////////////////////////////////////////////////
// SAVE BUSINESS SETTINGS
//////////////////////////////////////////////////

static Future<void>
saveBusinessSettings({
required String shopName,
required String ownerName,
required String address,
required String phone,
required String email,


String taxNumber = '',
String vatNumber = '',
String licenseNumber = '',

String website = '',
String companySlogan = '',

String receiptHeader =
    'SALES RECEIPT',

String receiptFooter =
    'Thank you for shopping with us',

String qrVerificationUrl =
    '',

bool showLogoOnReceipt =
    true,

String logoPath = '',

//////////////////////////////////////////////////
// TAX
//////////////////////////////////////////////////

bool enableTax = true,
double taxPercentage = 18.0,

//////////////////////////////////////////////////
// DISCOUNT
//////////////////////////////////////////////////

bool discountEnabled = true,

bool requireManagerDiscountApproval =
    true,

double maxDiscountPercentage =
    30.0,


}) async {
await saveSettings({
'shopName': shopName.trim(),
'ownerName': ownerName.trim(),
'address': address.trim(),
'phone': phone.trim(),
'email': email.trim(),


  'taxNumber': taxNumber.trim(),
  'vatNumber': vatNumber.trim(),
  'licenseNumber':
      licenseNumber.trim(),

  'website': website.trim(),

  'companySlogan':
      companySlogan.trim(),

  'receiptHeader':
      receiptHeader.trim(),

  'receiptFooter':
      receiptFooter.trim(),

  'qrVerificationUrl':
      qrVerificationUrl.trim(),

  'showLogoOnReceipt':
      showLogoOnReceipt,

  'logoPath':
      logoPath.trim(),

  //////////////////////////////////////////////////
  // TAX
  //////////////////////////////////////////////////

  'enableTax': enableTax,

  'taxPercentage':
      taxPercentage,

  //////////////////////////////////////////////////
  // DISCOUNT
  //////////////////////////////////////////////////

  'discountEnabled':
      discountEnabled,

  'requireManagerDiscountApproval':
      requireManagerDiscountApproval,

  'maxDiscountPercentage':
      maxDiscountPercentage,
});


}

//////////////////////////////////////////////////
// SAVE SECURITY
//////////////////////////////////////////////////

static Future<void>
saveSecuritySettings({
bool fingerprint = false,
bool biometricEnabled = false,
bool pinLoginEnabled = false,
bool autoLogoutEnabled = false,
String managerPin = '1234',
}) async {
await saveSettings({
'fingerprint': fingerprint,
'biometricEnabled':
biometricEnabled,
'pinLoginEnabled':
pinLoginEnabled,
'autoLogoutEnabled':
autoLogoutEnabled,
'managerPin': managerPin,
});
}

//////////////////////////////////////////////////
// SAVE CURRENCY
//////////////////////////////////////////////////

static Future<void>
saveCurrencySettings({
required String currencyName,
required String currencyCode,
required String currencySymbol,
}) async {
await saveSettings({
'currencyName':
currencyName,
'currencyCode':
currencyCode,
'currencySymbol':
currencySymbol,
});
}

//////////////////////////////////////////////////
// GET VALUE
//////////////////////////////////////////////////

static Future<dynamic> getValue(
String key,
) async {
final box = await _openBox();


return box.get(
  key,
  defaultValue:
      defaults[key],
);


}

//////////////////////////////////////////////////
// GET RECEIPT SETTINGS
//////////////////////////////////////////////////

static Future<Map<String, dynamic>>
getReceiptSettings() async {
return {
//////////////////////////////////////////////////
// TAX
//////////////////////////////////////////////////


'enableTax':
    await getValue(
  'enableTax',
),

'taxPercentage':
    await getValue(
  'taxPercentage',
),

//////////////////////////////////////////////////
// DISCOUNT
//////////////////////////////////////////////////

'discountEnabled':
    await getValue(
  'discountEnabled',
),

'requireManagerDiscountApproval':
    await getValue(
  'requireManagerDiscountApproval',
),

'maxDiscountPercentage':
    await getValue(
  'maxDiscountPercentage',
),

//////////////////////////////////////////////////
// RECEIPT APPEARANCE
//////////////////////////////////////////////////

'showLogoOnReceipt':
    await getValue(
  'showLogoOnReceipt',
),

//////////////////////////////////////////////////
// RECEIPT CONTENT
//////////////////////////////////////////////////

'receiptHeader':
    await getValue(
  'receiptHeader',
),

'receiptFooter':
    await getValue(
  'receiptFooter',
),

'qrVerificationUrl':
    await getValue(
  'qrVerificationUrl',
),


};
}
//////////////////////////////////////////////////
// GET BUSINESS SETTINGS
//////////////////////////////////////////////////

static Future<Map<String, dynamic>>
    getBusinessSettings() async {
  return {
    //////////////////////////////////////////////////
    // BUSINESS
    //////////////////////////////////////////////////

    'shopName':
        await getValue(
      'shopName',
    ),

    'ownerName':
        await getValue(
      'ownerName',
    ),

    'address':
        await getValue(
      'address',
    ),

    'phone':
        await getValue(
      'phone',
    ),

    'email':
        await getValue(
      'email',
    ),

    'taxNumber':
        await getValue(
      'taxNumber',
    ),

    'vatNumber':
        await getValue(
      'vatNumber',
    ),

    'licenseNumber':
        await getValue(
      'licenseNumber',
    ),

    'website':
        await getValue(
      'website',
    ),

    'companySlogan':
        await getValue(
      'companySlogan',
    ),

    'logoPath':
        await getValue(
      'logoPath',
    ),

    //////////////////////////////////////////////////
    // RECEIPT
    //////////////////////////////////////////////////

    'receiptHeader':
        await getValue(
      'receiptHeader',
    ),

    'receiptFooter':
        await getValue(
      'receiptFooter',
    ),

    'qrVerificationUrl':
        await getValue(
      'qrVerificationUrl',
    ),

    'showLogoOnReceipt':
        await getValue(
      'showLogoOnReceipt',
    ),

    //////////////////////////////////////////////////
    // TAX
    //////////////////////////////////////////////////

    'enableTax':
        await getValue(
      'enableTax',
    ),

    'taxPercentage':
        await getValue(
      'taxPercentage',
    ),

    //////////////////////////////////////////////////
    // DISCOUNT
    //////////////////////////////////////////////////

    'discountEnabled':
        await getValue(
      'discountEnabled',
    ),

    'requireManagerDiscountApproval':
        await getValue(
      'requireManagerDiscountApproval',
    ),

    'maxDiscountPercentage':
        await getValue(
      'maxDiscountPercentage',
    ),
  };
}

//////////////////////////////////////////////////
// GET SECURITY SETTINGS
//////////////////////////////////////////////////

static Future<Map<String, dynamic>>
    getSecuritySettings() async {
  return {
    'fingerprint':
        await getValue(
      'fingerprint',
    ),

    'biometricEnabled':
        await getValue(
      'biometricEnabled',
    ),

    'pinLoginEnabled':
        await getValue(
      'pinLoginEnabled',
    ),

    'autoLogoutEnabled':
        await getValue(
      'autoLogoutEnabled',
    ),

    'managerPin':
        await getValue(
      'managerPin',
    ),
  };
}

//////////////////////////////////////////////////
// GET CURRENCY SETTINGS
//////////////////////////////////////////////////

static Future<Map<String, dynamic>>
    getCurrencySettings() async {
  return {
    'currencyName':
        await getValue(
      'currencyName',
    ),

    'currencyCode':
        await getValue(
      'currencyCode',
    ),

    'currencySymbol':
        await getValue(
      'currencySymbol',
    ),
  };
}

//////////////////////////////////////////////////
// GET DISCOUNT SETTINGS
//////////////////////////////////////////////////

static Future<Map<String, dynamic>>
    getDiscountSettings() async {
  return {
    'discountEnabled':
        await getValue(
      'discountEnabled',
    ),

    'requireManagerDiscountApproval':
        await getValue(
      'requireManagerDiscountApproval',
    ),

    'maxDiscountPercentage':
        await getValue(
      'maxDiscountPercentage',
    ),
  };
}

//////////////////////////////////////////////////
// SAVE DISCOUNT SETTINGS
//////////////////////////////////////////////////

static Future<void>
    saveDiscountSettings({
  bool discountEnabled = true,

  bool requireManagerDiscountApproval =
      true,

  double maxDiscountPercentage =
      30.0,
}) async {
  await saveSettings({
    'discountEnabled':
        discountEnabled,

    'requireManagerDiscountApproval':
        requireManagerDiscountApproval,

    'maxDiscountPercentage':
        maxDiscountPercentage,
  });
}

//////////////////////////////////////////////////
// GET ALL SETTINGS
//////////////////////////////////////////////////

static Future<Map<String, dynamic>>
getAllSettings() async {
final box =
await _openBox();

final settings =
Map<String, dynamic>.from(
defaults,
);

settings.addAll(
Map<String, dynamic>.from(
box.toMap(),
),
);

return settings;
}

//////////////////////////////////////////////////
// SAVE SINGLE VALUE
//////////////////////////////////////////////////

static Future<void> saveValue({
  required String key,
  required dynamic value,
}) async {
  final box = await _openBox();

  await box.put(
    key,
    value,
  );

  await box.flush();
}

//////////////////////////////////////////////////
// DELETE VALUE
//////////////////////////////////////////////////

static Future<void> deleteValue(
  String key,
) async {
  final box = await _openBox();

  if (box.containsKey(key)) {
    await box.delete(key);
  }
}

//////////////////////////////////////////////////
// RESET BUSINESS SETTINGS
//////////////////////////////////////////////////

static Future<void>
    resetBusinessSettings() async {
  await saveBusinessSettings(
    shopName: 'Gilbatech POS',
    ownerName: 'Staff',
    address: '',
    phone: '',
    email: '',
  );
}

//////////////////////////////////////////////////
// VALIDATE MANAGER PIN
//////////////////////////////////////////////////

static Future<bool>
validateManagerPin(
  String pin,
) async {
  try {
    final savedPin =
        await getValue(
      'managerPin',
    );

    final enteredPin =
        pin
            .toString()
            .trim();

    final storedPin =
        savedPin
            ?.toString()
            .trim() ??
        '1234';

    debugPrint(
      'Entered PIN: "$enteredPin"',
    );

    debugPrint(
      'Stored PIN: "$storedPin"',
    );

    return enteredPin ==
        storedPin;
  } catch (e) {
    debugPrint(
      '[PIN VALIDATION ERROR] $e',
    );

    return false;
  }
}
//////////////////////////////////////////////////
// FORMAT MONEY
//////////////////////////////////////////////////

static Future<String> formatCurrency(
  double amount,
) async {

  final symbol = await getValue(
    'currencySymbol',
  );

  return NumberFormat(
    '$symbol #,##0.00',
  ).format(
    amount,
  );
}

//////////////////////////////////////////////////
// CLEAR SETTINGS
//////////////////////////////////////////////////

static Future<void>
clearSettings() async {
final box = await _openBox();


await box.clear();

await initializeDefaultSettings();


}

//////////////////////////////////////////////////
// CLOSE
//////////////////////////////////////////////////

static Future<void> close() async {
if (Hive.isBoxOpen(boxName)) {
await Hive.box(boxName)
.close();
}
}
}
