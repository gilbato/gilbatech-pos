class BusinessSettingsModel {
  //////////////////////////////////////////////////
  // BUSINESS
  //////////////////////////////////////////////////

  final String shopName;
  final String ownerName;
  final String address;
  final String phone;
  final String email;

  final String taxNumber;
  final String vatNumber;
  final String licenseNumber;

  final String website;
  final String companySlogan;

  //////////////////////////////////////////////////
  // RECEIPT
  //////////////////////////////////////////////////

  final String receiptHeader;
  final String receiptFooter;

  final String qrVerificationUrl;

  final bool showLogoOnReceipt;

  //////////////////////////////////////////////////
  // TAX
  //////////////////////////////////////////////////

  final bool enableTax;
  final double taxPercentage;

  //////////////////////////////////////////////////
  // DISCOUNT
  //////////////////////////////////////////////////

  final bool enableDiscount;

  final bool requireManagerDiscountApproval;

  final double maxDiscountPercentage;

  //////////////////////////////////////////////////
  // MEDIA
  //////////////////////////////////////////////////

  final String logoPath;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const BusinessSettingsModel({
    required this.shopName,
    required this.ownerName,
    required this.address,
    required this.phone,
    required this.email,

    required this.taxNumber,
    required this.vatNumber,
    required this.licenseNumber,

    required this.website,
    required this.companySlogan,

    required this.receiptHeader,
    required this.receiptFooter,

    required this.qrVerificationUrl,

    required this.showLogoOnReceipt,

    required this.enableTax,
    required this.taxPercentage,

    required this.enableDiscount,
    required this.requireManagerDiscountApproval,
    required this.maxDiscountPercentage,

    required this.logoPath,
  });

  //////////////////////////////////////////////////
  // TO MAP
  //////////////////////////////////////////////////

  Map<String, dynamic> toMap() {
    return {
      'shopName': shopName.trim(),
      'ownerName': ownerName.trim(),
      'address': address.trim(),
      'phone': phone.trim(),
      'email': email.trim(),

      'taxNumber': taxNumber.trim(),
      'vatNumber': vatNumber.trim(),
      'licenseNumber': licenseNumber.trim(),

      'website': website.trim(),
      'companySlogan': companySlogan.trim(),

      'receiptHeader': receiptHeader.trim(),
      'receiptFooter': receiptFooter.trim(),

      'qrVerificationUrl':
          qrVerificationUrl.trim(),

      'showLogoOnReceipt':
          showLogoOnReceipt,

      //////////////////////////////////////////////////
      // TAX
      //////////////////////////////////////////////////

      'enableTax': enableTax,

      'taxPercentage':
          taxPercentage,

      //////////////////////////////////////////////////
      // DISCOUNT
      //////////////////////////////////////////////////

      'enableDiscount':
          enableDiscount,

      'requireManagerDiscountApproval':
          requireManagerDiscountApproval,

      'maxDiscountPercentage':
          maxDiscountPercentage,

      //////////////////////////////////////////////////
      // MEDIA
      //////////////////////////////////////////////////

      'logoPath': logoPath.trim(),
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory BusinessSettingsModel.fromMap(
    Map<dynamic, dynamic>? map,
  ) {
    if (map == null) {
      return BusinessSettingsModel.empty();
    }

    return BusinessSettingsModel(
      shopName:
          map['shopName']
                  ?.toString() ??
              'Gilbatech POS',

      ownerName:
          map['ownerName']
                  ?.toString() ??
              '',

      address:
          map['address']
                  ?.toString() ??
              '',

      phone:
          map['phone']
                  ?.toString() ??
              '',

      email:
          map['email']
                  ?.toString() ??
              '',

      taxNumber:
          map['taxNumber']
                  ?.toString() ??
              '',

      vatNumber:
          map['vatNumber']
                  ?.toString() ??
              '',

      licenseNumber:
          map['licenseNumber']
                  ?.toString() ??
              '',

      website:
          map['website']
                  ?.toString() ??
              '',

      companySlogan:
          map['companySlogan']
                  ?.toString() ??
              '',

      receiptHeader:
          map['receiptHeader']
                  ?.toString() ??
              'SALES RECEIPT',

      receiptFooter:
          map['receiptFooter']
                  ?.toString() ??
              'Thank you for shopping with us',

      qrVerificationUrl:
          map['qrVerificationUrl']
                  ?.toString() ??
              '',

      showLogoOnReceipt:
          map['showLogoOnReceipt'] ??
              true,

      //////////////////////////////////////////////////
      // TAX
      //////////////////////////////////////////////////

      enableTax:
          map['enableTax'] ?? true,

      taxPercentage:
          (map['taxPercentage']
                      as num?)
                  ?.toDouble() ??
              18.0,

      //////////////////////////////////////////////////
      // DISCOUNT
      //////////////////////////////////////////////////

      enableDiscount:
          map['enableDiscount'] ?? true,

      requireManagerDiscountApproval:
          map[
                  'requireManagerDiscountApproval'] ??
              true,

      maxDiscountPercentage:
          (map['maxDiscountPercentage']
                      as num?)
                  ?.toDouble() ??
              30.0,

      //////////////////////////////////////////////////
      // MEDIA
      //////////////////////////////////////////////////

      logoPath:
          map['logoPath']
                  ?.toString() ??
              '',
    );
  }

  //////////////////////////////////////////////////
  // EMPTY
  //////////////////////////////////////////////////

  factory BusinessSettingsModel.empty() {
    return const BusinessSettingsModel(
      shopName: 'Gilbatech POS',

      ownerName: '',
      address: '',
      phone: '',
      email: '',

      taxNumber: '',
      vatNumber: '',
      licenseNumber: '',

      website: '',
      companySlogan: '',

      receiptHeader:
          'SALES RECEIPT',

      receiptFooter:
          'Thank you for shopping with us',

      qrVerificationUrl: '',

      showLogoOnReceipt: true,

      //////////////////////////////////////////////////
      // TAX
      //////////////////////////////////////////////////

      enableTax: true,
      taxPercentage: 18.0,

      //////////////////////////////////////////////////
      // DISCOUNT
      //////////////////////////////////////////////////

      enableDiscount: true,

      requireManagerDiscountApproval:
          true,

      maxDiscountPercentage: 30.0,

      //////////////////////////////////////////////////
      // MEDIA
      //////////////////////////////////////////////////

      logoPath: '',
    );
  }

  //////////////////////////////////////////////////
  // COPY WITH
  //////////////////////////////////////////////////

  BusinessSettingsModel copyWith({
    String? shopName,
    String? ownerName,
    String? address,
    String? phone,
    String? email,

    String? taxNumber,
    String? vatNumber,
    String? licenseNumber,

    String? website,
    String? companySlogan,

    String? receiptHeader,
    String? receiptFooter,

    String? qrVerificationUrl,

    bool? showLogoOnReceipt,

    bool? enableTax,
    double? taxPercentage,

    bool? enableDiscount,

    bool?
        requireManagerDiscountApproval,

    double? maxDiscountPercentage,

    String? logoPath,
  }) {
    return BusinessSettingsModel(
      shopName:
          shopName ?? this.shopName,

      ownerName:
          ownerName ?? this.ownerName,

      address:
          address ?? this.address,

      phone:
          phone ?? this.phone,

      email:
          email ?? this.email,

      taxNumber:
          taxNumber ?? this.taxNumber,

      vatNumber:
          vatNumber ?? this.vatNumber,

      licenseNumber:
          licenseNumber ??
              this.licenseNumber,

      website:
          website ?? this.website,

      companySlogan:
          companySlogan ??
              this.companySlogan,

      receiptHeader:
          receiptHeader ??
              this.receiptHeader,

      receiptFooter:
          receiptFooter ??
              this.receiptFooter,

      qrVerificationUrl:
          qrVerificationUrl ??
              this.qrVerificationUrl,

      showLogoOnReceipt:
          showLogoOnReceipt ??
              this.showLogoOnReceipt,

      enableTax:
          enableTax ?? this.enableTax,

      taxPercentage:
          taxPercentage ??
              this.taxPercentage,

      enableDiscount:
          enableDiscount ??
              this.enableDiscount,

      requireManagerDiscountApproval:
          requireManagerDiscountApproval ??
              this
                  .requireManagerDiscountApproval,

      maxDiscountPercentage:
          maxDiscountPercentage ??
              this.maxDiscountPercentage,

      logoPath:
          logoPath ?? this.logoPath,
    );
  }
}