class CustomerActivityTypes {
  CustomerActivityTypes._();

  //////////////////////////////////////////////////
  // PAYMENTS
  //////////////////////////////////////////////////

  static const String payment =
      'PAYMENT';

  static const String paymentDeleted =
      'PAYMENT_DELETED';

  static const String paymentReversed =
      'PAYMENT_REVERSED';

  //////////////////////////////////////////////////
  // CREDIT
  //////////////////////////////////////////////////

  static const String creditSale =
      'CREDIT_SALE';

  static const String creditLimitChanged =
      'CREDIT_LIMIT_CHANGED';

  static const String creditLimitAssigned =
      'CREDIT_LIMIT_ASSIGNED';

  static const String creditLimitApproved =
      'CREDIT_LIMIT_APPROVED';

  static const String creditApproval =
      'CREDIT_APPROVAL';

  static const String creditRejected =
      'CREDIT_REJECTED';

  static const String creditRecovered =
      'CREDIT_RECOVERED';

  static const String creditWrittenOff =
      'CREDIT_WRITTEN_OFF';

  static const String refund =
    'REFUND';    

  //////////////////////////////////////////////////
  // CUSTOMER STATUS
  //////////////////////////////////////////////////

  static const String blocked =
      'BLOCKED';

  static const String unblocked =
      'UNBLOCKED';

  static const String activated =
      'ACTIVATED';

  static const String deactivated =
      'DEACTIVATED';

  //////////////////////////////////////////////////
  // CUSTOMER PROFILE
  //////////////////////////////////////////////////

  static const String customerCreated =
      'CUSTOMER_CREATED';

  static const String customerDeleted =
      'CUSTOMER_DELETED';

  static const String profileUpdated =
      'PROFILE_UPDATED';

  static const String phoneChanged =
      'PHONE_CHANGED';

  static const String addressChanged =
      'ADDRESS_CHANGED';

  static const String emailChanged =
      'EMAIL_CHANGED';

  //////////////////////////////////////////////////
  // MANAGER ACTIONS
  //////////////////////////////////////////////////

  static const String managerApproval =
      'MANAGER_APPROVAL';

  static const String managerOverride =
      'MANAGER_OVERRIDE';

  static const String managerPinVerified =
      'MANAGER_PIN_VERIFIED';

  //////////////////////////////////////////////////
  // SMART BUDGET
  //////////////////////////////////////////////////

  static const String walletCreated =
      'WALLET_CREATED';

  static const String walletDeposit =
      'WALLET_DEPOSIT';

  static const String walletPurchase =
      'WALLET_PURCHASE';

  static const String walletRefund =
      'WALLET_REFUND';

  static const String walletAdjustment =
      'WALLET_ADJUSTMENT';

  //////////////////////////////////////////////////
  // NOTES & REMINDERS
  //////////////////////////////////////////////////

  static const String noteAdded =
      'NOTE_ADDED';

  static const String reminderAdded =
      'REMINDER_ADDED';

  //////////////////////////////////////////////////
  // SYSTEM
  //////////////////////////////////////////////////

  static const String imported =
      'IMPORTED';

  static const String exported =
      'EXPORTED';

  //////////////////////////////////////////////////
  // GROUPS
  //////////////////////////////////////////////////

  static const List<String>
      paymentActivities = [
    payment,
    paymentDeleted,
    paymentReversed,
  ];

  static const List<String>
    creditActivities = [
  creditSale,
  refund,
  creditLimitChanged,
  creditLimitAssigned,
  creditLimitApproved,
  creditApproval,
  creditRejected,
  creditRecovered,
  creditWrittenOff,
];

  static const List<String>
      customerStatusActivities = [
    blocked,
    unblocked,
    activated,
    deactivated,
  ];

  static const List<String>
      profileActivities = [
    customerCreated,
    customerDeleted,
    profileUpdated,
    phoneChanged,
    addressChanged,
    emailChanged,
  ];

  static const List<String>
      managerActivities = [
    managerApproval,
    managerOverride,
    managerPinVerified,
  ];

  static const List<String>
      walletActivities = [
    walletCreated,
    walletDeposit,
    walletPurchase,
    walletRefund,
    walletAdjustment,
  ];

  static const List<String>
      noteActivities = [
    noteAdded,
    reminderAdded,
  ];

  static const List<String>
      systemActivities = [
    imported,
    exported,
  ];

  //////////////////////////////////////////////////
  // ALL ACTIVITIES
  //////////////////////////////////////////////////

  static const List<String>
      allActivities = [
    ...paymentActivities,
    ...creditActivities,
    ...customerStatusActivities,
    ...profileActivities,
    ...managerActivities,
    ...walletActivities,
    ...noteActivities,
    ...systemActivities,
  ];
}