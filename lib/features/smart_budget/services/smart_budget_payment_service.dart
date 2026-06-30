
import '../constants/smart_budget_transaction_types.dart';
import 'smart_budget_account_service.dart';
import 'smart_budget_transaction_service.dart';
import '../models/smart_budget_transaction_model.dart';
import 'package:uuid/uuid.dart';

class SmartBudgetPaymentService {
  SmartBudgetPaymentService._();

  static Future<bool> processPayment({
    required String accountId,
    required double amount,
    required String saleNumber,
    required String cashier,
  }) async {

    final account =
        await SmartBudgetAccountService
            .getAccount(accountId);

    if (account == null) {
      return false;
    }

    //////////////////////////////////////////////////
    // VALIDATION
    //////////////////////////////////////////////////

    if (!account.canSpendAmount(
      amount,
    )) {
      return false;
    }

    final beforeBalance =
        account.balance;

    final afterBalance =
        beforeBalance - amount;

    //////////////////////////////////////////////////
    // UPDATE ACCOUNT
    //////////////////////////////////////////////////

    await SmartBudgetAccountService
        .updateAccount(
      account.copyWith(
        balance: afterBalance,

        totalSpent:
            account.totalSpent +
                amount,

        todaySpent:
            account.todaySpent +
                amount,

        currentMonthSpent:
            account
                    .currentMonthSpent +
                amount,

        lastTransactionDate:
            DateTime.now(),
      ),
    );

    //////////////////////////////////////////////////
    // TRANSACTION
    //////////////////////////////////////////////////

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
        .purchase,

      amount: amount,

      balanceBefore:
          beforeBalance,

      balanceAfter:
          afterBalance,

      referenceNumber:
          saleNumber,

      notes:
          'POS Purchase',

      performedBy:
          cashier,

      transactionDate:
          DateTime.now(),
    );

    await SmartBudgetTransactionService
        .createTransaction(
      transaction,
    );

    return true;
  }
}