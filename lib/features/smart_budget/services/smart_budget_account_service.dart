import '../models/smart_budget_account_model.dart';
import 'smart_budget_box_service.dart';
import 'package:uuid/uuid.dart';

import '../models/smart_budget_transaction_model.dart';
import '../constants/smart_budget_transaction_types.dart';
import 'smart_budget_transaction_service.dart';

class SmartBudgetAccountService {
SmartBudgetAccountService._();

//////////////////////////////////////////////////
// CREATE ACCOUNT
//////////////////////////////////////////////////

static Future<void> createAccount(
SmartBudgetAccountModel account,
) async {
final box =
await SmartBudgetBoxService
.getBox();


await box.put(
  account.id,
  account.toJson(),
);

await box.flush();


}

static Future<int>
getActiveAccountCount() async {

  final accounts =
      await getAccounts();

  return accounts
      .where(
        (account) =>
            account.isActive,
      )
      .length;
}

static Future<double>
getTotalDeposits() async {

  final accounts =
      await getAccounts();

  double total = 0;

  for (final account
      in accounts) {
    total +=
        account.totalDeposited;
  }

  return total;
}

static Future<void> deposit({
  required String accountId,
  required double amount,
}) async {

  final account =
      await getAccount(
    accountId,
  );

  if (account == null) {
    return;
  }

  final beforeBalance =
      account.balance;

  final afterBalance =
      beforeBalance + amount;

  //////////////////////////////////////////////////
  // UPDATE ACCOUNT
  //////////////////////////////////////////////////

  await updateAccount(
  account.copyWith(
    balance: afterBalance,
    totalDeposited:
        account.totalDeposited + amount,
    lastTransactionDate:
        DateTime.now(),
  ),
);

  //////////////////////////////////////////////////
  // RECORD TRANSACTION
  //////////////////////////////////////////////////

  final transaction =
    SmartBudgetTransactionModel(
  id: const Uuid().v4(),

  //////////////////////////////////////////////////
  // ACCOUNT
  //////////////////////////////////////////////////

  accountId: account.id,

  accountNumber:
      account.accountNumber,

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  customerId:
      account.customerId,

  customerName:
      account.customerName,

  //////////////////////////////////////////////////
  // TRANSACTION
  //////////////////////////////////////////////////

  transactionType:
      SmartBudgetTransactionTypes
          .deposit,

  amount: amount,

  balanceBefore:
      beforeBalance,

  balanceAfter:
      afterBalance,

  //////////////////////////////////////////////////
  // REFERENCE
  //////////////////////////////////////////////////

  referenceNumber:
      'DEP-${DateTime.now().millisecondsSinceEpoch}',

  notes:
      'Cash Deposit',

  //////////////////////////////////////////////////
  // USER
  //////////////////////////////////////////////////

  performedBy:
      'Admin',

  //////////////////////////////////////////////////
  // AUDIT
  //////////////////////////////////////////////////

  transactionDate:
      DateTime.now(),
);

  await SmartBudgetTransactionService
      .createTransaction(
    transaction,
  );
}

static Future<void> suspendAccount(
  String accountId,
) async {

  final account =
      await getAccount(
    accountId,
  );

  if (account == null) {
    return;
  }

  await updateAccount(
    account.copyWith(
      isActive: false,
    ),
  );
}

static Future<void> activateAccount(
  String accountId,
) async {

  final account =
      await getAccount(
    accountId,
  );

  if (account == null) {
    return;
  }

  await updateAccount(
    account.copyWith(
      isActive: true,
    ),
  );
}

static Future<void> depositAndRecord({
  required String accountId,
  required double amount,
  required String notes,
  required String performedBy,
}) async {
  final account =
      await getAccount(accountId);

  if (account == null) {
    return;
  }

  final beforeBalance =
      account.balance;

  final afterBalance =
      beforeBalance + amount;

  await updateAccount(
  account.copyWith(
    balance: afterBalance,
    totalDeposited:
        account.totalDeposited + amount,
    lastTransactionDate:
        DateTime.now(),
  ),
);

  final transaction =
    SmartBudgetTransactionModel(
  id: const Uuid().v4(),
  accountId: account.id,
  accountNumber:
      account.accountNumber,
  customerId:
      account.customerId,
  customerName:
      account.customerName,
  transactionType:
      SmartBudgetTransactionTypes
          .deposit,
  amount: amount,
  balanceBefore:
      beforeBalance,
  balanceAfter:
      afterBalance,
  referenceNumber:
      'DEP-${DateTime.now().millisecondsSinceEpoch}',
  notes: notes,
  performedBy:
      performedBy,
  transactionDate:
      DateTime.now(),
);

await SmartBudgetTransactionService
    .createTransaction(
  transaction,
);
}



static Future<bool> spend({
  required String accountId,
  required double amount,
  required String notes,
  required String performedBy,
}) async {
  final account =
      await getAccount(
    accountId,
  );

  if (account == null) {
    return false;
  }

  if (!account.canSpendAmount(
        amount,
      )) {
    return false;
  }

  final beforeBalance =
      account.balance;

  final afterBalance =
      beforeBalance - amount;

  await updateAccount(
    account.copyWith(
      balance: afterBalance,
      totalSpent:
          account.totalSpent +
              amount,
      todaySpent:
          account.todaySpent +
              amount,
      currentMonthSpent:
          account.currentMonthSpent +
              amount,
      lastTransactionDate:
          DateTime.now(),
    ),
  );

  final transaction =
      SmartBudgetTransactionModel(
    id: const Uuid().v4(),

    accountId:
        account.id,

    accountNumber:
        account.accountNumber,

    customerId:
        account.customerId,

    customerName:
        account.customerName,

    transactionType:
        SmartBudgetTransactionTypes
            .purchase,

    amount: amount,

    balanceBefore:
        beforeBalance,

    balanceAfter:
        afterBalance,

    referenceNumber:
        'POS-${DateTime.now().millisecondsSinceEpoch}',

    notes: notes,

    performedBy:
        performedBy,

    transactionDate:
        DateTime.now(),
  );

  await SmartBudgetTransactionService
      .createTransaction(
    transaction,
  );

  return true;
}

static Future<
List<SmartBudgetAccountModel>>
getExpiringAccounts({
  int withinDays = 7,
}) async {
  final accounts =
      await getAccounts();

  final cutoff =
      DateTime.now().add(
    Duration(days: withinDays),
  );

  return accounts.where(
    (account) =>
        account.expiryDate != null &&
        account.expiryDate!
            .isBefore(cutoff),
  ).toList();
}

static Future<double>
getTotalSpent() async {
  final accounts =
      await getAccounts();

  double total = 0;

  for (final account
      in accounts) {
    total +=
        account.totalSpent;
  }

  return total;
}

static Future<double>
getTodaySpent() async {
  final accounts =
      await getAccounts();

  double total = 0;

  for (final account
      in accounts) {
    total +=
        account.todaySpent;
  }

  return total;
}

static Future<double>
getMonthlySpent() async {
  final accounts =
      await getAccounts();

  double total = 0;

  for (final account
      in accounts) {
    total +=
        account.currentMonthSpent;
  }

  return total;
}

static Future<
SmartBudgetAccountModel?>
getAccountByCustomer(
  String customerId,
) async {
  final accounts =
      await getAccounts();

  try {
    return accounts.firstWhere(
      (account) =>
          account.customerId ==
          customerId,
    );
  } catch (_) {
    return null;
  }
}

static Future<
List<SmartBudgetAccountModel>>
getLowBalanceAccounts({
  double threshold = 10000,
}) async {
  final accounts =
      await getAccounts();

  return accounts.where(
    (account) =>
        account.balance <= threshold,
  ).toList();
}

static Future<void>
processAutoTopUps() async {
  final accounts =
      await getAccounts();

  for (final account
      in accounts) {
    if (account.autoTopUpEnabled &&
        account.balance <=
            account.autoTopUpAmount) {
      await deposit(
        accountId: account.id,
        amount:
            account.autoTopUpAmount,
      );
    }
  }
}




//////////////////////////////////////////////////
// UPDATE ACCOUNT
//////////////////////////////////////////////////

static Future<void> updateAccount(
SmartBudgetAccountModel account,
) async {
final box =
await SmartBudgetBoxService
.getBox();


await box.put(
  account.id,
  account.toJson(),
);

await box.flush();


}

//////////////////////////////////////////////////
// DELETE ACCOUNT
//////////////////////////////////////////////////

static Future<void> deleteAccount(
String accountId,
) async {
final box =
await SmartBudgetBoxService
.getBox();


await box.delete(accountId);

await box.flush();


}

//////////////////////////////////////////////////
// GET ACCOUNT
//////////////////////////////////////////////////

static Future<
SmartBudgetAccountModel?> getAccount(
String accountId,
) async {
final box =
await SmartBudgetBoxService
.getBox();


final data =
    box.get(accountId);

if (data == null) {
  return null;
}

return SmartBudgetAccountModel
    .fromJson(
  Map<String, dynamic>.from(
    data,
  ),
);


}

//////////////////////////////////////////////////
// GET ALL ACCOUNTS
//////////////////////////////////////////////////

static Future<
List<SmartBudgetAccountModel>>
getAccounts() async {
final box =
await SmartBudgetBoxService
.getBox();


return box.values
    .map(
      (e) =>
          SmartBudgetAccountModel
              .fromJson(
        Map<String, dynamic>.from(
          e,
        ),
      ),
    )
    .toList();


}

//////////////////////////////////////////////////
// ACCOUNT COUNT
//////////////////////////////////////////////////

static Future<int>
getAccountCount() async {
return (await getAccounts())
.length;
}

//////////////////////////////////////////////////
// TOTAL BALANCE
//////////////////////////////////////////////////

static Future<double>
getTotalBalances() async {
final accounts =
await getAccounts();


double total = 0;

for (final account
    in accounts) {
  total += account.balance;
}

return total;


}
}
