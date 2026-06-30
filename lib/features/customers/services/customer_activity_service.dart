import '../models/customer_activity_model.dart';
import 'customer_activity_box_service.dart';
import '../models/customer_activity_types.dart';

class CustomerActivityService {
  CustomerActivityService._();

  //////////////////////////////////////////////////
  // ADD ACTIVITY
  //////////////////////////////////////////////////

  static Future<void> addActivity(
    CustomerActivityModel activity,
  ) async {
    final box =
        await CustomerActivityBoxService
            .getBox();

    await box.put(
      activity.id,
      activity.toJson(),
    );

    await box.flush();
  }

  //////////////////////////////////////////////////
// GET CUSTOMER ACTIVITIES BY TYPE
//////////////////////////////////////////////////

static Future<List<CustomerActivityModel>>
    getActivitiesByType(
  String customerId,
  String type,
) async {

  final activities =
      await getCustomerActivities(
    customerId,
  );

  return activities
      .where(
        (e) => e.type == type,
      )
      .toList();
}

//////////////////////////////////////////////////
// GET CREDIT ACTIVITIES
//////////////////////////////////////////////////

static Future<List<CustomerActivityModel>>
    getCreditActivities(
  String customerId,
) async {

  final activities =
      await getCustomerActivities(
    customerId,
  );

 return activities.where(
  (e) =>
      CustomerActivityTypes
          .creditActivities
          .contains(
            e.type,
          ),
).toList();
}

//////////////////////////////////////////////////
// GET LAST ACTIVITY
//////////////////////////////////////////////////

static Future<CustomerActivityModel?>
    getLastActivity(
  String customerId,
) async {

  final activities =
      await getCustomerActivities(
    customerId,
  );

  if (activities.isEmpty) {
    return null;
  }

  return activities.first;
}

//////////////////////////////////////////////////
// GET LAST CREDIT SALE
//////////////////////////////////////////////////

static Future<CustomerActivityModel?>
    getLastCreditSale(
  String customerId,
) async {

 final credits =
    await getActivitiesByType(
  customerId,
  CustomerActivityTypes
      .creditSale,
);

  if (credits.isEmpty) {
    return null;
  }

  return credits.first;
}

//////////////////////////////////////////////////
// TOTAL CREDIT ISSUED
//////////////////////////////////////////////////

static Future<double>
    getTotalCreditIssued(
  String customerId,
) async {

  final credits =
    await getActivitiesByType(
  customerId,
  CustomerActivityTypes
      .creditSale,
);

  double total = 0;

  for (final activity
      in credits) {

    total += activity.amount;
  }

  return total;
}

//////////////////////////////////////////////////
// TOTAL PAYMENTS
//////////////////////////////////////////////////

static Future<double>
    getTotalPayments(
  String customerId,
) async {

  final payments =
    await getActivitiesByType(
  customerId,
  CustomerActivityTypes
      .payment,
);

  double total = 0;

  for (final activity
      in payments) {

    total += activity.amount;
  }

  return total;
}

  //////////////////////////////////////////////////
  // GET CUSTOMER ACTIVITIES
  //////////////////////////////////////////////////

  static Future<
      List<CustomerActivityModel>>
      getCustomerActivities(
    String customerId,
  ) async {
    final box =
        await CustomerActivityBoxService
            .getBox();

    final activities =
        box.values
            .map(
              (e) =>
                  CustomerActivityModel
                      .fromJson(
                Map<String, dynamic>.from(
                  e,
                ),
              ),
            )
            .where(
              (e) =>
                  e.customerId ==
                  customerId,
            )
            .toList();

    activities.sort(
      (a, b) =>
          b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    return activities;
  }

  //////////////////////////////////////////////////
  // GET ALL ACTIVITIES
  //////////////////////////////////////////////////

  static Future<
      List<CustomerActivityModel>>
      getAllActivities() async {
    final box =
        await CustomerActivityBoxService
            .getBox();

    final activities =
        box.values
            .map(
              (e) =>
                  CustomerActivityModel
                      .fromJson(
                Map<String, dynamic>.from(
                  e,
                ),
              ),
            )
            .toList();

    activities.sort(
      (a, b) =>
          b.createdAt.compareTo(
        a.createdAt,
      ),
    );

    return activities;
  }
//////////////////////////////////////////////////
// CURRENT RISK LEVEL
//////////////////////////////////////////////////

static Future<String>
    getCurrentRiskLevel(
  String customerId,
) async {

  final credits =
      await getCreditActivities(
    customerId,
  );

  for (final activity
      in credits) {

    if (activity.riskLevel !=
        null) {
      return activity.riskLevel!;
    }
  }

  return 'LOW';
}

//////////////////////////////////////////////////
// CURRENT EXPOSURE
//////////////////////////////////////////////////

static Future<double>
    getCurrentExposure(
  String customerId,
) async {

  final lastCredit =
      await getLastCreditSale(
    customerId,
  );

  return lastCredit
          ?.outstandingAfter ??
      0;
}

//////////////////////////////////////////////////
// CREDIT SUMMARY
//////////////////////////////////////////////////

static Future<
    Map<String, dynamic>>
    getCreditSummary(
  String customerId,
) async {

  final totalCredit =
      await getTotalCreditIssued(
    customerId,
  );

  final totalPayments =
      await getTotalPayments(
    customerId,
  );

  final exposure =
      await getCurrentExposure(
    customerId,
  );

  final risk =
      await getCurrentRiskLevel(
    customerId,
  );

  return {
    'totalCredit':
        totalCredit,
    'totalPayments':
        totalPayments,
    'exposure':
        exposure,
    'riskLevel':
        risk,
  };
}
  //////////////////////////////////////////////////
  // CLEAR
  //////////////////////////////////////////////////

  static Future<void>
      clearActivities() async {
    final box =
        await CustomerActivityBoxService
            .getBox();

    await box.clear();
  }
}