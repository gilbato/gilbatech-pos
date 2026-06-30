import '../../features/auth/models/user_role.dart';

class PermissionService {

  PermissionService._();

  //////////////////////////////////////////////////
  // BASIC ROLE CHECKS
  //////////////////////////////////////////////////

  static bool isOwner(
    UserRole role,
  ) {

    return role ==
        UserRole.owner;
  }

  static bool isManager(
    UserRole role,
  ) {

    return role ==
        UserRole.manager;
  }

  static bool isCashier(
    UserRole role,
  ) {

    return role ==
        UserRole.cashier;
  }

  static bool isManagement(
    UserRole role,
  ) {

    return

        isOwner(role)

        ||

        isManager(role);
  }

  //////////////////////////////////////////////////
  // DASHBOARD
  //////////////////////////////////////////////////

  static bool canAccessDashboard(
    UserRole role,
  ) {

    return true;
  }

  static bool canViewAnalytics(
    UserRole role,
  ) {

    return !isCashier(
      role,
    );
  }

  static bool canViewFinancialData(
    UserRole role,
  ) {

    return !isCashier(
      role,
    );
  }

  //////////////////////////////////////////////////
  // USER MANAGEMENT
  //////////////////////////////////////////////////

  static bool canManageUsers(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  //////////////////////////////////////////////////
  // SETTINGS
  //////////////////////////////////////////////////

  static bool canAccessSettings(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  static bool canConfigureSystem(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  //////////////////////////////////////////////////
  // BACKUP
  //////////////////////////////////////////////////

  static bool canCreateBackup(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  static bool canRestoreBackup(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  static bool canExportBackupToEmail(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  //////////////////////////////////////////////////
  // AUDIT
  //////////////////////////////////////////////////

  static bool canAccessAuditLogs(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  //////////////////////////////////////////////////
  // PRODUCTS
  //////////////////////////////////////////////////

  static bool canManageProducts(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  static bool canManageCategories(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  static bool canManageInventory(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  //////////////////////////////////////////////////
  // SALES
  //////////////////////////////////////////////////

  static bool canCreateSales(
    UserRole role,
  ) {

    return true;
  }

  static bool canHoldSales(
    UserRole role,
  ) {

    return true;
  }

  static bool canVoidSales(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  static bool canDeleteSales(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  //////////////////////////////////////////////////
  // PAYMENT TYPES
  //////////////////////////////////////////////////

  static bool canProcessCash(
    UserRole role,
  ) {

    return true;
  }

  static bool canProcessMobileMoney(
    UserRole role,
  ) {

    return true;
  }

  static bool canProcessBankPayment(
    UserRole role,
  ) {

    return true;
  }

  static bool canCreateCreditSale(
    UserRole role,
  ) {

    return true;
  }

  static bool canApproveCreditSale(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  static bool canAccessCustomers(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  static bool canCreateCustomers(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  static bool canDeleteCustomers(
    UserRole role,
  ) {

    return isOwner(
      role,
    );
  }

  static bool canViewCustomerStatements(
    UserRole role,
  ) {

    return !isCashier(
      role,
    );
  }

  //////////////////////////////////////////////////
  // REPORTS
  //////////////////////////////////////////////////

  static bool canViewReports(
    UserRole role,
  ) {

    return !isCashier(
      role,
    );
  }

  static bool canExportReports(
    UserRole role,
  ) {

    return isManagement(
      role,
    );
  }

  //////////////////////////////////////////////////
  // RECEIPTS
  //////////////////////////////////////////////////

  static bool canPrintReceipt(
    UserRole role,
  ) {

    return true;
  }

  static bool canPrintQrReceipt(
    UserRole role,
  ) {

    return !isCashier(
      role,
    );
  }

  //////////////////////////////////////////////////
  // ROLE PRIORITY
  //////////////////////////////////////////////////

  static int getRolePriority(
    UserRole role,
  ) {

    switch(role){

      case UserRole.owner:

        return 3;

      case UserRole.manager:

        return 2;

      case UserRole.cashier:

        return 1;
    }
  }

  //////////////////////////////////////////////////
  // AUTHORITY
  //////////////////////////////////////////////////

  static bool hasHigherAuthority({

    required UserRole currentRole,

    required UserRole targetRole,

  }) {

    return

        getRolePriority(
            currentRole)

        >

        getRolePriority(
            targetRole);
  }

  //////////////////////////////////////////////////
  // LABEL
  //////////////////////////////////////////////////

  static String getRoleLabel(
    UserRole role,
  ) {

    switch(role){

      case UserRole.owner:

        return 'Owner';

      case UserRole.manager:

        return 'Manager';

      case UserRole.cashier:

        return 'Cashier';
    }
  }

  //////////////////////////////////////////////////
  // DESCRIPTION
  //////////////////////////////////////////////////

  static String getRoleDescription(
    UserRole role,
  ) {

    switch(role){

      case UserRole.owner:

        return
        'Full system governance';

      case UserRole.manager:

        return
        'Operational supervision';

      case UserRole.cashier:

        return
        'Sales processing';
    }
  }
}