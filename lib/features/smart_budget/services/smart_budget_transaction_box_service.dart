import 'package:hive_flutter/hive_flutter.dart';

class SmartBudgetTransactionBoxService {
SmartBudgetTransactionBoxService._();

static const String boxName =
'smart_budget_transactions_box';

static Future<Box<Map>> getBox() async {
if (Hive.isBoxOpen(boxName)) {
return Hive.box<Map>(
boxName,
);
}


return await Hive.openBox<Map>(
  boxName,
);


}
}
