import 'package:hive_flutter/hive_flutter.dart';

class SmartBudgetBoxService {
SmartBudgetBoxService._();

static const String boxName =
'smart_budget_accounts_box';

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
