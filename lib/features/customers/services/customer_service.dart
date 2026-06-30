import 'package:flutter/foundation.dart';

import '../models/customer_model.dart';
import 'customer_box_service.dart';
import 'customer_activity_logger.dart';

class CustomerService {
CustomerService._();

//////////////////////////////////////////////////
// GET ALL CUSTOMERS
//////////////////////////////////////////////////

static Future<List<CustomerModel>>
getCustomers() async {
final box =
await CustomerBoxService.getBox();


return box.values
    .map(
      (e) => CustomerModel.fromJson(
        Map<String, dynamic>.from(e),
      ),
    )
    .toList();


}

//////////////////////////////////////////////////
// GET CUSTOMER BY ID
//////////////////////////////////////////////////

static Future<CustomerModel?> getCustomerById(
String id,
) async {
final box =
await CustomerBoxService.getBox();


final data = box.get(id);

if (data == null) {
  return null;
}

return CustomerModel.fromJson(
  Map<String, dynamic>.from(data),
);


}

//////////////////////////////////////////////////
// GET CUSTOMER BY PHONE
//////////////////////////////////////////////////

static Future<CustomerModel?>
getCustomerByPhone(
String phoneNumber,
) async {
final customers =
await getCustomers();


try {
  return customers.firstWhere(
    (customer) =>
        customer.phoneNumber
            .trim() ==
        phoneNumber.trim(),
  );
} catch (_) {
  return null;
}


}

//////////////////////////////////////////////////
// ADD CUSTOMER
//////////////////////////////////////////////////

static Future<void> addCustomer(
CustomerModel customer,
) async {
final box =
await CustomerBoxService.getBox();


await box.put(
  customer.id,
  customer.toJson(),
);

await box.flush();


}

//////////////////////////////////////////////////
// UPDATE CUSTOMER
//////////////////////////////////////////////////

static Future<void> updateCustomer(
CustomerModel customer,
) async {
final box =
await CustomerBoxService.getBox();


await box.put(
  customer.id,
  customer.toJson(),
);

await box.flush();


}

//////////////////////////////////////////////////
// DELETE CUSTOMER
//////////////////////////////////////////////////

static Future<void> deleteCustomer(
String customerId,
) async {
final box =
await CustomerBoxService.getBox();


await box.delete(customerId);

await box.flush();


}

//////////////////////////////////////////////////
// BLACKLIST CUSTOMER
//////////////////////////////////////////////////

static Future<void>
blacklistCustomer(
String customerId,
) async {
final customer =
await getCustomerById(
customerId,
);


if (customer == null) {
  return;
}

await updateCustomer(
  customer.copyWith(
    isBlocked: true,
  ),
);

await CustomerActivityLogger
    .blocked(
  customerId: customer.id,
);

}

//////////////////////////////////////////////////
// UNBLACKLIST CUSTOMER
//////////////////////////////////////////////////

static Future<void>
unblacklistCustomer(
String customerId,
) async {
final customer =
await getCustomerById(
customerId,
);


if (customer == null) {
  return;
}

await updateCustomer(
  customer.copyWith(
    isBlocked: false,
  ),
);

await CustomerActivityLogger
    .unblocked(
  customerId: customer.id,
);

}

///////////////////////////////////////////////////
// ADD CREDIT DEBT
//////////////////////////////////////////////////

static Future<void> addCreditDebt({
  required String customerId,
  required double amount,
}) async {

  debugPrint(
    'ADD CREDIT -> customerId: $customerId',
  );

  final customer =
      await getCustomerById(
    customerId,
  );

  if (customer == null) {
    debugPrint(
      'Customer not found: $customerId',
    );
    return;
  }

  final newTotalCredit =
      customer.totalCredit + amount;

  final newOutstanding =
      (newTotalCredit -
              customer.totalPaid)
          .clamp(
    0.0,
    double.infinity,
  );

  final updatedCustomer =
      customer.copyWith(
    totalCredit:
        newTotalCredit,
    outstandingBalance:
        newOutstanding,
  );

  await updateCustomer(
    updatedCustomer,
  );

  debugPrint(
    'Credit updated for ${customer.fullName}',
  );
}

//////////////////////////////////////////////////
// REVERSE CREDIT DEBT
//////////////////////////////////////////////////

static Future<void> reverseCreditDebt({
  required String customerId,
  required double amount,
}) async {
  debugPrint(
    'REVERSE CREDIT -> customerId: $customerId',
  );

  final customer =
      await getCustomerById(
    customerId,
  );

  if (customer == null) {
    debugPrint(
      'Customer not found: $customerId',
    );
    return;
  }

  final newTotalCredit =
      (customer.totalCredit - amount)
          .clamp(
    0.0,
    double.infinity,
  );

  final newOutstanding =
      (newTotalCredit -
              customer.totalPaid)
          .clamp(
    0.0,
    double.infinity,
  );

  final updatedCustomer =
      customer.copyWith(
    totalCredit:
        newTotalCredit,
    outstandingBalance:
        newOutstanding,
  );

  await updateCustomer(
    updatedCustomer,
  );

  debugPrint(
    'Credit reversed for ${customer.fullName}',
  );
}

//////////////////////////////////////////////////
// RECORD PAYMENT
//////////////////////////////////////////////////

static Future<void> recordPayment({
required String customerId,
required double amount,
}) async {
final customer =
await getCustomerById(
customerId,
);


if (customer == null) {
  return;
}
final outstanding =
    customer.outstandingBalance;

if (outstanding <= 0) {
  throw Exception(
    'Customer has no outstanding balance',
  );
}

if (amount > outstanding) {
  throw Exception(
    'Payment exceeds outstanding balance',
  );
}

final newTotalPaid =
    customer.totalPaid + amount;

final newOutstanding =
    (customer.totalCredit -
     newTotalPaid)
        .clamp(
          0.0,
          double.infinity,
        );

final updatedCustomer =
    customer.copyWith(
  totalPaid: newTotalPaid,
  outstandingBalance:
      newOutstanding,
);

await updateCustomer(
  updatedCustomer,
);

}

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

static Future<int>
getCustomerCount() async {
return (await getCustomers())
.length;
}

static Future<double>
getTotalOutstandingDebt() async {
final customers =
await getCustomers();


double total = 0;

for (final customer
    in customers) {
  total +=
      customer
          .outstandingBalance;
}

return total;


}

static Future<double>
getTotalCustomerCredit() async {
final customers =
await getCustomers();


double total = 0;

for (final customer
    in customers) {
  total += customer.totalCredit;
}

return total;


}
}
