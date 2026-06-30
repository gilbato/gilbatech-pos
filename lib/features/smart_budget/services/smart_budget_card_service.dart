class SmartBudgetCardService {
  SmartBudgetCardService._();

  static String generateAccountNumber() {
    final now =
        DateTime.now()
            .millisecondsSinceEpoch;

    return 'SBA-$now';
  }

  static String generateCardNumber() {
    final now =
        DateTime.now()
            .millisecondsSinceEpoch;

    return 'CARD-$now';
  }

  static String generateQrCode() {
    final now =
        DateTime.now()
            .millisecondsSinceEpoch;

    return 'QR-$now';
  }
}