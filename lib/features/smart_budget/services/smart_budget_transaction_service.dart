import '../models/smart_budget_transaction_model.dart';
import 'smart_budget_transaction_box_service.dart';

class SmartBudgetTransactionService {
SmartBudgetTransactionService._();

//////////////////////////////////////////////////
// CREATE TRANSACTION
//////////////////////////////////////////////////

static Future<void> createTransaction(
SmartBudgetTransactionModel transaction,
) async {
final box =
await SmartBudgetTransactionBoxService
.getBox();


await box.put(
  transaction.id,
  transaction.toJson(),
);

await box.flush();


}

//////////////////////////////////////////////////
// GET ALL TRANSACTIONS
//////////////////////////////////////////////////

static Future<
List<SmartBudgetTransactionModel>>
getTransactions() async {
final box =
await SmartBudgetTransactionBoxService
.getBox();


return box.values
    .map(
      (e) =>
          SmartBudgetTransactionModel
              .fromJson(
        Map<String, dynamic>.from(e),
      ),
    )
    .toList();


}

//////////////////////////////////////////////////
// GET TRANSACTION BY ID
//////////////////////////////////////////////////

static Future<
SmartBudgetTransactionModel?>
getTransaction(
String transactionId,
) async {
final box =
await SmartBudgetTransactionBoxService
.getBox();


final data =
    box.get(transactionId);

if (data == null) {
  return null;
}

return SmartBudgetTransactionModel
    .fromJson(
  Map<String, dynamic>.from(data),
);


}

//////////////////////////////////////////////////
// GET BY ACCOUNT
//////////////////////////////////////////////////

static Future<
List<SmartBudgetTransactionModel>>
getByAccount(
String accountId,
) async {
final transactions =
await getTransactions();


return transactions
    .where(
      (transaction) =>
          transaction.accountId ==
          accountId,
    )
    .toList();


}

//////////////////////////////////////////////////
// COMPATIBILITY METHOD
//////////////////////////////////////////////////

static Future<
List<SmartBudgetTransactionModel>>
getTransactionsByAccount(
String accountId,
) async {
return getByAccount(
accountId,
);
}

//////////////////////////////////////////////////
// GET BY CUSTOMER
//////////////////////////////////////////////////

static Future<
List<SmartBudgetTransactionModel>>
getByCustomer(
String customerId,
) async {
final transactions =
await getTransactions();


return transactions
    .where(
      (transaction) =>
          transaction.customerId ==
          customerId,
    )
    .toList();


}

//////////////////////////////////////////////////
// DELETE TRANSACTION
//////////////////////////////////////////////////

static Future<void> deleteTransaction(
String transactionId,
) async {
final box =
await SmartBudgetTransactionBoxService
.getBox();


await box.delete(
  transactionId,
);

await box.flush();


}

//////////////////////////////////////////////////
// TRANSACTION COUNT
//////////////////////////////////////////////////

static Future<int>
getTransactionCount() async {
return (await getTransactions())
.length;
}

//////////////////////////////////////////////////
// TOTAL TRANSACTION AMOUNT
//////////////////////////////////////////////////

static Future<double>
getTotalTransactionAmount() async {
final transactions =
await getTransactions();


double total = 0;

for (final transaction
    in transactions) {
  total +=
      transaction.amount;
}

return total;


}
}
