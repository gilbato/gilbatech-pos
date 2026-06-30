import '../models/customer_credit_summary_model.dart';
import '../models/sale_model.dart';
import '../../customers/services/customer_service.dart';

import 'sales_box_service.dart';

class CreditCustomerService {
  //////////////////////////////////////////////////
  // NORMALIZE PHONE
  //////////////////////////////////////////////////

  String _normalizePhone(
    String phone,
  ) {
    return phone
        .trim()
        .replaceAll(' ', '')
        .replaceAll('-', '');
  }

  //////////////////////////////////////////////////
  // ALL CUSTOMER CREDIT SALES
  //////////////////////////////////////////////////

  Future<List<SaleModel>> getCustomerCredits(
    String phone,
  ) async {
    final box =
        await SalesBoxService.openBox();

    final normalizedPhone =
        _normalizePhone(phone);

    return box.values
        .map(
          (data) => SaleModel.fromMap(
            Map<String, dynamic>.from(
              data,
            ),
          ),
        )
        .where(
          (sale) =>
              _normalizePhone(
                sale.customerPhone,
              ) ==
              normalizedPhone,
        )
        .toList();
  }

  //////////////////////////////////////////////////
// OUTSTANDING CREDIT SALES
//////////////////////////////////////////////////

Future<List<SaleModel>>
    getOutstandingCredits(
  String phone,
) async {

  final credits =
      await getCustomerCredits(
    phone,
  );

  return credits
      .where(
        (sale) =>
            sale.balance > 0 &&
            !sale.isVoided &&
            !sale.isRefunded,
      )
      .toList();
}
  //////////////////////////////////////////////////
// OUTSTANDING BALANCE
//////////////////////////////////////////////////

Future<double> getOutstandingBalance(
  String phone,
) async {
  final credits =
      await getOutstandingCredits(
    phone,
  );

  double total = 0;

  for (final sale in credits) {
    total += sale.balance;
  }

  return total;
}

  //////////////////////////////////////////////////
  // ACTIVE LOANS
  //////////////////////////////////////////////////

  Future<int> getActiveLoans(
    String phone,
  ) async {
    final credits =
        await getOutstandingCredits(
      phone,
    );

    return credits.length;
  }

  //////////////////////////////////////////////////
  // OVERDUE LOANS
  //////////////////////////////////////////////////

  Future<int> getOverdueLoans(
    String phone,
  ) async {
    final credits =
        await getOutstandingCredits(
      phone,
    );

    return credits
        .where(
          (sale) => sale.isOverdue,
        )
        .length;
  }

 //////////////////////////////////////////////////
// CUSTOMER SUMMARY
//////////////////////////////////////////////////

Future<CustomerCreditSummaryModel>
    getSummary(
  String phone,
) async {

  final outstandingBalance =
      await getOutstandingBalance(
    phone,
  );

  final activeLoans =
      await getActiveLoans(
    phone,
  );

  final overdueLoans =
      await getOverdueLoans(
    phone,
  );

  final lastSale =
      await getLastCreditSale(
    phone,
  );

  final riskLevel =
      await getRiskLevel(
    phone,
  );

  //////////////////////////////////////////////////
  // GET REAL CUSTOMER
  //////////////////////////////////////////////////

  final customer =
      await CustomerService
          .getCustomerByPhone(
    phone,
  );

  return CustomerCreditSummaryModel(

  customerId:
      customer?.id ?? '',

  customerName:
      customer?.fullName ??
      lastSale?.customerName ??
      '',

  customerPhone:
      phone,

  outstandingBalance:
      outstandingBalance,

  creditLimit:
      customer?.creditLimit ?? 0,

  availableCredit:
      ((customer?.creditLimit ?? 0) -
              outstandingBalance)
          .clamp(
        0.0,
        double.infinity,
      ),

  activeLoans:
      activeLoans,

  overdueLoans:
      overdueLoans,

  riskLevel:
      riskLevel,

  lastCreditDate:
      lastSale?.createdAt,
);
}
  //////////////////////////////////////////////////
  // HAS PENDING CREDIT
  //////////////////////////////////////////////////

  Future<bool> hasPendingCredit(
    String phone,
  ) async {
    return await getOutstandingBalance(
          phone,
        ) >
        0;
  }

  //////////////////////////////////////////////////
  // LAST CREDIT SALE
  //////////////////////////////////////////////////

  Future<SaleModel?> getLastCreditSale(
    String phone,
  ) async {
    final credits =
        await getCustomerCredits(
      phone,
    );

    if (credits.isEmpty) {
      return null;
    }

    credits.sort(
      (a, b) => b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    return credits.first;
  }

  //////////////////////////////////////////////////
  // CUSTOMER EXISTS
  //////////////////////////////////////////////////

  Future<bool> customerExists(
    String phone,
  ) async {
    final sales =
        await getCustomerCredits(
      phone,
    );

    return sales.isNotEmpty;
  }

  //////////////////////////////////////////////////
  // CUSTOMER NAME
  //////////////////////////////////////////////////

  Future<String?> getCustomerName(
    String phone,
  ) async {
    final lastSale =
        await getLastCreditSale(
      phone,
    );

    return lastSale?.customerName;
  }

  //////////////////////////////////////////////////
  // CUSTOMER RISK LEVEL
  //////////////////////////////////////////////////

  Future<String> getRiskLevel(
  String phone,
) async {

  final customer =
      await CustomerService
          .getCustomerByPhone(
    phone,
  );

  if (customer == null) {
    return 'LOW';
  }

  final outstanding =
      await getOutstandingBalance(
    phone,
  );

  final overdue =
      await getOverdueLoans(
    phone,
  );

  if (overdue > 0) {
    return 'HIGH';
  }

  if (customer.creditLimit <= 0) {
    return 'HIGH';
  }

  final utilization =
      outstanding /
      customer.creditLimit;

  if (utilization >= 1.0) {
    return 'HIGH';
  }

  if (utilization >= 0.70) {
    return 'MEDIUM';
  }

  return 'LOW';
}

  //////////////////////////////////////////////////
  // CREDIT EXPOSURE
  //////////////////////////////////////////////////

  Future<double> getCreditExposure(
    String phone,
  ) async {
    return await getOutstandingBalance(
      phone,
    );
  }

  //////////////////////////////////////////////////
  // CUSTOMER CREDIT PROFILE
  //////////////////////////////////////////////////

  Future<Map<String, dynamic>?>
      getCustomerProfile(
    String phone,
  ) async {
    final lastSale =
        await getLastCreditSale(
      phone,
    );

    if (lastSale == null) {
      return null;
    }

    final debt =
        await getOutstandingBalance(
      phone,
    );

    final activeLoans =
        await getActiveLoans(
      phone,
    );

    final overdueLoans =
        await getOverdueLoans(
      phone,
    );

    final risk =
        await getRiskLevel(
      phone,
    );

    return {
      'customerName':
          lastSale.customerName,
      'customerPhone':
          lastSale.customerPhone,
      'outstandingDebt':
          debt,
      'activeLoans':
          activeLoans,
      'overdueLoans':
          overdueLoans,
      'riskLevel':
          risk,
      'lastCreditDate':
          lastSale.createdAt,
    };
  }
}