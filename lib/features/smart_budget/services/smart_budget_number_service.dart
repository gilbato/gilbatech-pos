class SmartBudgetNumberService {
SmartBudgetNumberService._();

static String accountNumber() {
final now =
DateTime.now()
.millisecondsSinceEpoch;


return 'SBA-$now';


}

static String cardNumber() {
final now =
DateTime.now()
.millisecondsSinceEpoch;


return 'CARD-$now';


}

static String qrCode() {
final now =
DateTime.now()
.millisecondsSinceEpoch;


return 'QR-$now';


}
}
