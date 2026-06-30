import 'app_permissions.dart';

class RolePermissions {

  //////////////////////////////////////////////////
  // ADMIN
  //////////////////////////////////////////////////

  static final admin = [

    AppPermissions.makeSale,

    AppPermissions.refundSale,

    AppPermissions.voidSale,

    AppPermissions.creditSale,

    AppPermissions.manageProducts,

    AppPermissions.manageCategories,

    AppPermissions.manageInventory,

    AppPermissions.manageCustomers,

    AppPermissions.customerCredit,

    AppPermissions.viewReports,

    AppPermissions.exportReports,

    AppPermissions.createBackup,

    AppPermissions.restoreBackup,

    AppPermissions.manageUsers,
  ];

  //////////////////////////////////////////////////
  // MANAGER
  //////////////////////////////////////////////////

  static final manager = [

    AppPermissions.makeSale,

    AppPermissions.refundSale,

    AppPermissions.creditSale,

    AppPermissions.manageProducts,

    AppPermissions.manageInventory,

    AppPermissions.manageCustomers,

    AppPermissions.viewReports,

    AppPermissions.exportReports,
  ];

  //////////////////////////////////////////////////
  // CASHIER
  //////////////////////////////////////////////////

  static final cashier = [

    AppPermissions.makeSale,
  ];
}