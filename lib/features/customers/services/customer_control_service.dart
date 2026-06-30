import '../../auth/models/user_role.dart';
import '../../../core/security/permission_service.dart';
import '../../sales/widgets/manager_pin_dialog.dart';
import 'package:flutter/material.dart';

import 'customer_service.dart';

class CustomerControlService {
  CustomerControlService._();

  //////////////////////////////////////////////////
  // EDIT CUSTOMER
  //////////////////////////////////////////////////

  static Future<bool> canEditCustomer(
    UserRole role,
  ) async {
    return PermissionService
        .isManagement(role);
  }

  //////////////////////////////////////////////////
  // BLOCK CUSTOMER
  //////////////////////////////////////////////////

  static Future<bool> blockCustomer({
    required String customerId,
    required UserRole role,
    required BuildContext context,
  }) async {

    if (!PermissionService
        .isManagement(role)) {
      return false;
    }

    final approved =
        await ManagerPinDialog.show(
      context,
      permission:
          'Block Customer',
    );

    if (!approved) {
      return false;
    }

    final customer =
        await CustomerService
            .getCustomerById(
      customerId,
    );

    if (customer == null) {
      return false;
    }

    final updatedCustomer = customer.copyWith(
  isBlocked: true,
);

await CustomerService.updateCustomer(
  updatedCustomer,
);

    await CustomerService
        .updateCustomer(
      customer,
    );

    return true;
  }

  //////////////////////////////////////////////////
  // UNBLOCK
  //////////////////////////////////////////////////

  static Future<bool> unblockCustomer({
    required String customerId,
    required UserRole role,
    required BuildContext context,
  }) async {

    if (!PermissionService
        .isManagement(role)) {
      return false;
    }

    final approved =
        await ManagerPinDialog.show(
      context,
      permission:
          'Unblock Customer',
    );

    if (!approved) {
      return false;
    }

    final customer =
        await CustomerService
            .getCustomerById(
      customerId,
    );

    if (customer == null) {
      return false;
    }

    final updatedCustomer = customer.copyWith(
  isBlocked: false,
);

await CustomerService.updateCustomer(
  updatedCustomer,
);

    await CustomerService
        .updateCustomer(
      customer,
    );

    return true;
  }

  
}