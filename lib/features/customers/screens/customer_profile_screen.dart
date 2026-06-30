import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import 'customer_payment_screen.dart';
import 'customer_statement_screen.dart';
import 'customer_analytics_screen.dart';
import 'customer_risk_dashboard.dart';
import '../services/customer_service.dart';
import '../../../shared/utils/currency_helper.dart';
import 'customer_activity_screen.dart';
import '../services/customer_activity_logger.dart';
import '../models/customer_activity_types.dart';
import '../../../features/sales/widgets/manager_pin_dialog.dart';



class CustomerProfileScreen extends StatefulWidget {
  final CustomerModel customer;

  const CustomerProfileScreen({
    super.key,
    required this.customer,
  });

  @override
  State<CustomerProfileScreen> createState() =>
      _CustomerProfileScreenState();
}

class _CustomerProfileScreenState
    extends State<CustomerProfileScreen> {

String creditLimitText = '';
String totalCreditText = '';
String totalPaidText = '';
String outstandingText = '';

Future<void> loadCurrencyValues() async {
  final freshCustomer =
      await CustomerService.getCustomerById(
    customer!.id,
  );

  if (freshCustomer == null) {
    return;
  }

  customer = freshCustomer;

  creditLimitText =
      await CurrencyHelper.money(
    freshCustomer.creditLimit,
  );

  totalCreditText =
      await CurrencyHelper.money(
    freshCustomer.totalCredit,
  );

  totalPaidText =
      await CurrencyHelper.money(
    freshCustomer.totalPaid,
  );

  outstandingText =
      await CurrencyHelper.money(
    freshCustomer.outstandingBalance,
  );

  if (mounted) {
    setState(() {});
  }
}
  //////////////////////////////////////////////////
  // CUSTOMER STATE
  //////////////////////////////////////////////////

  CustomerModel? customer;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    customer = widget.customer;
    loadCurrencyValues();
  }

  //////////////////////////////////////////////////
  // RELOAD CUSTOMER
  //////////////////////////////////////////////////

  Future<void> reloadCustomer() async {
  final updated =
      await CustomerService.getCustomerById(
    widget.customer.id,
  );

  if (updated == null || !mounted) {
    return;
  }

  setState(() {
    customer = updated;
  });

  await loadCurrencyValues();
}

Future<void> showCustomerControlMenu() async {

  final customer = this.customer!;

  showModalBottomSheet(
    context: context,
    builder: (_) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            ListTile(
              leading: Icon(
                customer.isBlocked
                    ? Icons.lock_open
                    : Icons.block,
                color: Colors.red,
              ),
              title: Text(
                customer.isBlocked
                    ? 'Unblock Customer'
                    : 'Block Customer',
              ),
              onTap: () async {

  Navigator.pop(context);

  final approved =
      await ManagerPinDialog.show(
    context,
    permission:
        customer.isBlocked
            ? 'Unblock Customer'
            : 'Block Customer',
  );

  if (!approved) {
    return;
  }

  await CustomerActivityLogger.log(
  customerId: customer.id,
  type: CustomerActivityTypes.managerApproval,
  title: 'Manager Approval',
  description:
      customer.isBlocked
          ? 'Manager approved customer unblocking'
          : 'Manager approved customer blocking',
);

  if (customer.isBlocked) {

    await CustomerService
        .unblacklistCustomer(
      customer.id,
    );

  } else {

    await CustomerService
        .blacklistCustomer(
      customer.id,
    );
  }

  await reloadCustomer();
},
            ),

            const Divider(),

            ListTile(
              leading: const Icon(
                Icons.credit_score,
                color: Colors.blue,
              ),
              title: const Text(
                'Change Credit Limit',
              ),
              onTap: () async {

                Navigator.pop(context);

               final approved =
    await ManagerPinDialog.show(
  context,
  permission:
      'Change Credit Limit',
);

if (!approved) {
  return;
}

await CustomerActivityLogger.log(
  customerId: customer.id,
  type:
      CustomerActivityTypes
          .managerApproval,
  title:
      'Manager Approval',
  description:
      'Manager approved credit limit change',
);

await showCreditLimitDialog();
              },
            ),
          ],
        ),
      );
    },
  );
} 

Future<void> showCreditLimitDialog() async {

  final customer = this.customer!;

  final controller =
      TextEditingController(
    text:
        customer.creditLimit
            .toStringAsFixed(0),
  );

  final result =
      await showDialog<double>(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text(
          'Change Credit Limit',
        ),

        content: TextField(
          controller: controller,
          keyboardType:
              TextInputType.number,

          decoration:
              const InputDecoration(
            labelText:
                'New Credit Limit',
          ),
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text(
              'Cancel',
            ),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                context,
                double.tryParse(
                  controller.text,
                ),
              );
            },
            child: const Text(
              'Save',
            ),
          ),
        ],
      );
    },
  );

  if (result == null) {
    return;
  }
 final oldLimit =
    customer.creditLimit;

await CustomerService.updateCustomer(
  customer.copyWith(
    creditLimit: result,
  ),
);

final oldLimitText =
    await CurrencyHelper.money(
  oldLimit,
);

final newLimitText =
    await CurrencyHelper.money(
  result,
);

await CustomerActivityLogger.log(
  customerId: customer.id,
  type:
      CustomerActivityTypes
          .creditLimitChanged,
  title:
      'Credit Limit Changed',
  description:
    '$oldLimitText → $newLimitText',
);

await reloadCustomer();
  if (mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Credit limit updated',
        ),
      ),
    );
  }
}

Future<void> showEditCustomerDialog() async {

  final customer = this.customer!;

  final nameController =
      TextEditingController(
    text: customer.fullName,
  );

  final phoneController =
      TextEditingController(
    text: customer.phoneNumber,
  );

  final emailController =
      TextEditingController(
    text: customer.email,
  );

  final addressController =
      TextEditingController(
    text: customer.address,
  );

  final result =
      await showDialog<bool>(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text(
          'Edit Customer',
        ),

        content:
            SingleChildScrollView(
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [

              TextField(
                controller:
                    nameController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Full Name',
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              TextField(
                controller:
                    phoneController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Phone Number',
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              TextField(
                controller:
                    emailController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Email',
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              TextField(
                controller:
                    addressController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Address',
                ),
              ),
            ],
          ),
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(
                context,
                false,
              );
            },
            child:
                const Text(
              'Cancel',
            ),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                context,
                true,
              );
            },
            child:
                const Text(
              'Save',
            ),
          ),
        ],
      );
    },
  );

  if (result != true) {
    return;
  }

  await saveCustomerChanges(
    customer,
    nameController.text.trim(),
    phoneController.text.trim(),
    emailController.text.trim(),
    addressController.text.trim(),
  );
}

Future<void> saveCustomerChanges(
  CustomerModel customer,
  String newName,
  String newPhone,
  String newEmail,
  String newAddress,
) async {

  //////////////////////////////////////////////////
  // DUPLICATE PHONE CHECK
  //////////////////////////////////////////////////

  final existing =
      await CustomerService
          .getCustomerByPhone(
    newPhone,
  );

  if (existing != null &&
      existing.id != customer.id) {

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Phone number already exists',
          ),
        ),
      );
    }

    return;
  }

  //////////////////////////////////////////////////
  // LOG CHANGES
  //////////////////////////////////////////////////

  if (customer.fullName !=
      newName) {

    await CustomerActivityLogger.log(
      customerId: customer.id,
      type:
          CustomerActivityTypes
              .profileUpdated,
      title:
          'Name Changed',
      description:
          '${customer.fullName} → $newName',
    );
  }

  if (customer.phoneNumber !=
      newPhone) {

    await CustomerActivityLogger.log(
      customerId: customer.id,
      type:
          CustomerActivityTypes
              .phoneChanged,
      title:
          'Phone Changed',
      description:
          '${customer.phoneNumber} → $newPhone',
    );
  }

  if (customer.email !=
      newEmail) {

    await CustomerActivityLogger.log(
      customerId: customer.id,
      type:
          CustomerActivityTypes
              .emailChanged,
      title:
          'Email Changed',
      description:
          '${customer.email} → $newEmail',
    );
  }

  if (customer.address !=
      newAddress) {

    await CustomerActivityLogger.log(
      customerId: customer.id,
      type:
          CustomerActivityTypes
              .addressChanged,
      title:
          'Address Changed',
      description:
          '${customer.address} → $newAddress',
    );
  }

  //////////////////////////////////////////////////
  // SAVE CUSTOMER
  //////////////////////////////////////////////////

  await CustomerService
      .updateCustomer(
    customer.copyWith(
      fullName: newName,
      phoneNumber: newPhone,
      email: newEmail,
      address: newAddress,
    ),
  );

  await reloadCustomer();
}

  Widget buildKpiCard({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
}) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: color,
          size: 28,
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: color,
            ),
          ),
        ),

        const SizedBox(height: 6),

        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

Widget actionCard({
  required String title,
  required IconData icon,
  required VoidCallback onTap,
  Color? iconColor,
}) {
  return Card(
    elevation: 3,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: iconColor,
            ),

            const SizedBox(height: 6),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  @override
Widget build(BuildContext context) {
  final customer =
      this.customer!;

  final names = customer.fullName
      .replaceAll('.', ' ')
      .split(' ')
      .where((e) =>
          e.isNotEmpty &&
          ![
            'dr',
            'mr',
            'mrs',
            'ms',
            'bishop',
            'pastor'
          ].contains(
            e.toLowerCase(),
          ))
      .toList();

  final initials = names
      .take(2)
      .map((e) => e[0])
      .join()
      .toUpperCase();

  final utilization =
      customer.creditLimit > 0
          ? ((customer.outstandingBalance /
                  customer.creditLimit) *
              100)
              .round()
          : 0;

  String riskLevel;

  if (utilization < 30) {
    riskLevel = 'LOW';
  } else if (utilization < 70) {
    riskLevel = 'MEDIUM';
  } else {
    riskLevel = 'HIGH';
  }

  Color riskColor;

  if (utilization < 30) {
    riskColor = Colors.green;
  } else if (utilization < 70) {
    riskColor = Colors.orange;
  } else {
    riskColor = Colors.red;
  }

  final outstandingDays = 17;

  return Scaffold(
    appBar: AppBar(
      title: Text(
        customer.fullName,
      ),
    ),

      body: ListView(
        padding:
            const EdgeInsets.all(16),

        children: [

          //////////////////////////////////////////////////
// CUSTOMER INFO
//////////////////////////////////////////////////

Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [

        CircleAvatar(
          radius: 36,
          backgroundColor:
              Colors.blue.shade50,
          child: Text(
            initials,
            style: const TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 12),

        Text(
          customer.fullName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          customer.customerCode,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 15,
          ),
        ),

        const SizedBox(height: 16),

        const Divider(),

        const SizedBox(height: 12),

        Row(
          children: [
            const Icon(
              Icons.phone,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                customer.phoneNumber,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            const Icon(
              Icons.email,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                customer.email,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            const Icon(
              Icons.location_on,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                customer.address,
              ),
            ),
          ],
        ),
      ],
    ),
  ),
),

const SizedBox(height: 20),

//////////////////////////////////////////////////
// CREDIT HEALTH
//////////////////////////////////////////////////

Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        const Text(
          'Credit Health',
          style: TextStyle(
            fontSize: 18,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [

            Chip(
              avatar: Icon(
                Icons.shield,
                color: riskColor,
                size: 18,
              ),
              label: Text(
                '$riskLevel RISK',
              ),
            ),

            const Chip(
              avatar: Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 18,
              ),
              label: Text(
                'CURRENT',
              ),
            ),

            Chip(
              avatar: const Icon(
                Icons.pie_chart,
                color: Colors.blue,
                size: 18,
              ),
              label: Text(
                '$utilization% UTILIZED',
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        LinearProgressIndicator(
          value: utilization / 100,
          color: riskColor,
          minHeight: 10,
          borderRadius:
              BorderRadius.circular(20),
        ),

        const SizedBox(height: 12),

        Text(
          'Outstanding Days: $outstandingDays',
          style: const TextStyle(
            fontWeight:
                FontWeight.w500,
          ),
        ),
      ],
    ),
  ),
),

const SizedBox(height: 20),
          //////////////////////////////////////////////////
          // FINANCIAL OVERVIEW
          //////////////////////////////////////////////////

          const Text(
            'Financial Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          GridView.count(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  crossAxisCount: 2,
  childAspectRatio: 1.1,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
            children: [

              buildKpiCard(
                title: 'Credit Limit',
                value: creditLimitText,
                icon:
                    Icons.credit_score,
                color: Colors.blue,
              ),

              buildKpiCard(
                title: 'Total Credit',
                value: totalCreditText,
                icon:
                    Icons.account_balance_wallet,
                color: Colors.orange,
              ),

              buildKpiCard(
                title: 'Total Paid',
                value: totalPaidText,
                icon:
                    Icons.payments,
                color: Colors.green,
              ),

              buildKpiCard(
                title: 'Outstanding',
                value: outstandingText,
                icon:
                    Icons.warning,
                color: Colors.red,
              ),
            ],
          ),

          const SizedBox(height: 24),

          //////////////////////////////////////////////////
// ACTIONS
//////////////////////////////////////////////////

const Text(
  'Actions',
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 12),

GridView.count(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  crossAxisCount: 2,
  childAspectRatio: 1.1,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  children: [

    actionCard(
      title: 'Payment',
      icon: Icons.payments,
      iconColor: Colors.green,
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CustomerPaymentScreen(
              customer: customer,
            ),
          ),
        );

        if (result == true) {
          await reloadCustomer();
        }
      },
    ),

    actionCard(
      title: 'Statement',
      icon: Icons.receipt_long,
      iconColor: Colors.blue,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CustomerStatementScreen(
              customer: customer,
            ),
          ),
        );
      },
    ),

    actionCard(
      title: 'Analytics',
      icon: Icons.analytics,
      iconColor: Colors.orange,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const CustomerAnalyticsScreen(),
          ),
        );
      },
    ),

    actionCard(
  title: 'Risk',
  icon: Icons.shield,
  iconColor: Colors.red,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const CustomerRiskDashboard(),
      ),
    );
  },
),

actionCard(
  title: 'Activity',
  icon: Icons.history,
  iconColor: Colors.indigo,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CustomerActivityScreen(
          customerId: customer.id,
          customerName:
              customer.fullName,
        ),
      ),
    );
  },
),

actionCard(
  title: 'Edit',
  icon: Icons.edit,
  iconColor: Colors.blue,
  onTap: () async {

    final approved =
        await ManagerPinDialog.show(
      context,
      permission:
          'Edit Customer',
    );

    if (!approved) {
      return;
    }

    await showEditCustomerDialog();
  },
),

actionCard(
  title: 'Control',
  icon: Icons.admin_panel_settings,
  iconColor: Colors.red,
  onTap: () {
    showCustomerControlMenu();
  },
),

  ],
),

        ],
      ),
    );
  }
}
    
  