import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/customer_service.dart';
import '../../../shared/utils/currency_helper.dart';

import '../widgets/customer_add_dialog.dart';

import 'customer_profile_screen.dart';
import 'customer_analytics_screen.dart';
import 'customer_risk_dashboard.dart';
import 'customer_blacklist_screen.dart';
import '../../smart_budget/screens/smart_budget_dashboard_screen.dart';
import '../services/customer_control_service.dart';

class CustomersScreen extends StatefulWidget {
  final dynamic currentRole;

  const CustomersScreen({
    super.key,
    this.currentRole,
  });

  @override
  State<CustomersScreen> createState() =>
      _CustomersScreenState();
}

class _CustomersScreenState
    extends State<CustomersScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final searchController =
      TextEditingController();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool isLoading = true;

  List<CustomerModel> customers = [];

  List<CustomerModel> filteredCustomers =
      [];

   String currencySymbol = '';
   Map<String, String> customerLimitText = {};
   Map<String, String> customerOutstandingText = {};
   Map<String, String> customerCreditText = {};

   String totalDebtText = '';


Future<void> loadCurrencyValues() async {
  customerLimitText.clear();
  customerOutstandingText.clear();

  for (final customer in customers) {
    customerLimitText[customer.id] =
        await CurrencyHelper.money(
      customer.creditLimit,
    );

    customerOutstandingText[customer.id] =
        await CurrencyHelper.money(
      customer.outstandingBalance,
    );
  }

  double totalDebt = 0;

  for (final customer in customers) {
    totalDebt += customer.outstandingBalance;
  }

  totalDebtText =
      await CurrencyHelper.money(
    totalDebt,
  );

  if (mounted) {
    setState(() {});
  }
}
  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

 @override
void initState() {
  super.initState();

  loadCustomers();
 

  searchController.addListener(
    filterCustomers,
  );
}

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadCustomers() async {
    setState(() {
      isLoading = true;
    });

    final data =
    await CustomerService.getCustomers();

if (!context.mounted) return;

setState(() {
  customers = data;
  filteredCustomers = data;
});

await loadCurrencyValues();

if (mounted) {
  setState(() {
    isLoading = false;
  });
}
  }


  //////////////////////////////////////////////////
  // FILTER
  //////////////////////////////////////////////////

  void filterCustomers() {
    final query =
        searchController.text
            .trim()
            .toLowerCase();

    setState(() {
      filteredCustomers =
          customers.where((customer) {
        return customer.fullName
                .toLowerCase()
                .contains(query) ||
            customer.phoneNumber
                .toLowerCase()
                .contains(query) ||
            customer.customerCode
                .toLowerCase()
                .contains(query);
      }).toList();
    });
  }
 
  

  //////////////////////////////////////////////////
// METRIC
//////////////////////////////////////////////////

Widget buildMetric(
  String title,
  String value,
  Color color,
) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [

      SizedBox(
        height: 24,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),

      const SizedBox(
        height: 6,
      ),

      Text(
        title,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}

  Widget dashboardCard({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
}) {
  return Expanded(
    child: Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 22,
            ),
          ),

          SizedBox(
            height: 34,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    final blockedCustomers =
        customers
            .where(
              (e) => e.isBlocked,
            )
            .length;

    

    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          'Customer Management',
        ),
      ),

      floatingActionButtonLocation:
    FloatingActionButtonLocation.endFloat,

floatingActionButton:
          FloatingActionButton.extended(
        onPressed: () async {
          final created =
              await showDialog<bool>(
            context: context,
            builder: (_) =>
                const CustomerAddDialog(),
          );

          if (created == true) {
            await loadCustomers();
          }
        },

        icon: const Icon(
          Icons.person_add,
        ),

        label:
            const Text(
          'Add Customer',
        ),
      ),

      body: RefreshIndicator(
        onRefresh: loadCustomers,

        child: isLoading
            ? const Center(
                child:
                    CircularProgressIndicator(),
              )
            : ListView(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                children: [
                  //////////////////////////////////////////////////
                  // DASHBOARD
                  //////////////////////////////////////////////////

                  Row(
                    children: [
                      dashboardCard(
                        title:
                            'Customers',
                        value:
                            customers.length
                                .toString(),
                        icon:
                            Icons.people,
                        color:
                            Colors.blue,
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      dashboardCard(
                        title:
                            'Blocked',
                        value:
                            blockedCustomers
                                .toString(),
                        icon:
                            Icons.block,
                        color:
                            Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Row(
                    children: [
                      dashboardCard(
                        title:
                            'Outstanding',
                        value: totalDebtText,
                            
                        icon:
                            Icons.account_balance_wallet,
                        color:
                            Colors.orange,
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      dashboardCard(
                        title:
                            'Active',
                        value:
                            (customers.length -
                                    blockedCustomers)
                                .toString(),
                        icon:
                            Icons.check_circle,
                        color:
                            Colors.green,
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  //////////////////////////////////////////////////
                  // SEARCH
                  //////////////////////////////////////////////////

                  TextField(
                    controller:
                        searchController,

                    decoration:
                        InputDecoration(
                      hintText:
                          'Search customer...',
                      prefixIcon:
                          const Icon(
                        Icons.search,
                      ),

                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

 //////////////////////////////////////////////////
// QUICK ACTIONS
//////////////////////////////////////////////////

GridView.count(
  shrinkWrap: true,
  physics:
      const NeverScrollableScrollPhysics(),

  crossAxisCount: 2,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  childAspectRatio: 2.8,

  children: [

    OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        padding:
            const EdgeInsets.symmetric(
          vertical: 16,
        ),
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            16,
          ),
        ),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const CustomerAnalyticsScreen(),
          ),
        );
      },
      icon: const Icon(
        Icons.analytics,
        color: Colors.blue,
      ),
      label: const Text(
        'Analytics',
        style: TextStyle(
          fontWeight:
              FontWeight.w600,
        ),
      ),
    ),

    OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        padding:
            const EdgeInsets.symmetric(
          vertical: 16,
        ),
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            16,
          ),
        ),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const CustomerRiskDashboard(),
          ),
        );
      },
      icon: const Icon(
        Icons.shield,
        color: Colors.orange,
      ),
      label: const Text(
        'Risk Dashboard',
        style: TextStyle(
          fontWeight:
              FontWeight.w600,
        ),
      ),
    ),

    OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        padding:
            const EdgeInsets.symmetric(
          vertical: 16,
        ),
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            16,
          ),
        ),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const CustomerBlacklistScreen(),
          ),
        );
      },
      icon: const Icon(
        Icons.block,
        color: Colors.red,
      ),
      label: const Text(
        'Blacklist',
        style: TextStyle(
          fontWeight:
              FontWeight.w600,
        ),
      ),
    ),
OutlinedButton.icon(
  style: OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(
      vertical: 16,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const SmartBudgetDashboardScreen(),
      ),
    );
  },
  icon: const Icon(
    Icons.account_balance_wallet,
    color: Colors.deepPurple,
  ),
  label: const Text(
    'Smart Budget',
    style: TextStyle(
      fontWeight: FontWeight.w600,
    ),
  ),
),
  ],
),

const SizedBox(height: 20),


  //////////////////////////////////////////////////
// CUSTOMER LIST
//////////////////////////////////////////////////

if (filteredCustomers.isEmpty)
  const Center(
    child: Padding(
      padding: EdgeInsets.all(40),
      child: Text(
        'No customers found',
      ),
    ),
  ),

...filteredCustomers.map(
  (customer) {

    //////////////////////////////////////////////////
// CREDIT UTILIZATION
//////////////////////////////////////////////////

final outstanding =
    double.tryParse(
      (customerOutstandingText[
              customer.id] ??
          '0')
          .replaceAll(
            RegExp(r'[^0-9.]'),
            '',
          ),
    ) ??
    0;

final utilization =
    customer.creditLimit > 0
        ? outstanding /
            customer.creditLimit
        : 0.0;

final riskPercent =
    utilization * 100;

//////////////////////////////////////////////////
// RISK LEVEL
//////////////////////////////////////////////////

final riskLabel =
    customer.isBlocked
        ? 'BLOCKED'
        : riskPercent >= 100
            ? 'CRITICAL'
            : riskPercent >= 70
                ? 'HIGH'
                : riskPercent >= 40
                    ? 'MEDIUM'
                    : 'LOW';

final riskColor =
    riskLabel == 'BLOCKED'
        ? Colors.red
        : riskLabel == 'CRITICAL'
            ? Colors.red
            : riskLabel == 'HIGH'
                ? Colors.deepOrange
                : riskLabel == 'MEDIUM'
                    ? Colors.orange
                    : Colors.green;
return Container(
  margin: const EdgeInsets.only(bottom: 16),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  ),
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [

 Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [

    CircleAvatar(
      radius: 32,
      backgroundColor: Colors.blue.shade50,
      child: Text(
        customer.fullName
            .split(' ')
            .take(2)
            .map((e) => e[0])
            .join()
            .toUpperCase(),
        style: TextStyle(
          color: Colors.blue.shade700,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
    ),

    const SizedBox(width: 14),

    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            customer.fullName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            customer.phoneNumber,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            'ID: ${customer.customerCode}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: customer.isBlocked
                      ? Colors.red.withValues(alpha: 0.1)
                      : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Icon(
                      customer.isBlocked
                          ? Icons.block
                          : Icons.check_circle,
                      size: 14,
                      color: customer.isBlocked
                          ? Colors.red
                          : Colors.green,
                    ),

                    const SizedBox(width: 4),

                    Text(
                      customer.isBlocked
                          ? 'Blocked'
                          : 'Active',
                      style: TextStyle(
                        color: customer.isBlocked
                            ? Colors.red
                            : Colors.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              if (customer.isBlocked)
  Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 4,
    ),
    decoration: BoxDecoration(
      color: Colors.red.withValues(
        alpha: 0.1,
      ),
      borderRadius: BorderRadius.circular(
        20,
      ),
    ),
    child: const Text(
      'Credit Disabled',
      style: TextStyle(
        color: Colors.red,
        fontWeight: FontWeight.w600,
        fontSize: 11,
      ),
    ),
  )
else
  Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 4,
    ),
    decoration: BoxDecoration(
      color: riskColor.withValues(
        alpha: 0.1,
      ),
      borderRadius: BorderRadius.circular(
        20,
      ),
    ),
    child: Text(
      '$riskLabel Risk',
      style: TextStyle(
        color: riskColor,
        fontWeight: FontWeight.w600,
        fontSize: 11,
      ),
    ),
  ),
            ],
          ),
        ],
      ),
    ),
  ],
),

const SizedBox(height: 16),
//////////////////////////////////////////////////
// CREDIT USAGE
//////////////////////////////////////////////////

Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [

    Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
      children: [

        Text(
  customer.isBlocked
      ? 'DISABLED'
      : riskLabel,
  style: TextStyle(
    color: riskColor,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  ),
),

        Text(
  customer.isBlocked
      ? 'BLOCKED'
      : '${riskPercent.toStringAsFixed(0)}%',
  style: TextStyle(
    color: riskColor,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  ),
),
      ],
    ),

    const SizedBox(height: 8),

    ClipRRect(
      borderRadius:
          BorderRadius.circular(12),
      child: LinearProgressIndicator(
        value: utilization.clamp(
          0.0,
          1.0,
        ),
        minHeight: 10,
        backgroundColor:
            Colors.grey.shade200,
        valueColor:
            AlwaysStoppedAnimation<Color>(
          riskColor,
        ),
      ),
    ),

    const SizedBox(height: 8),

    Text(
      '${customerOutstandingText[customer.id] ?? ''} of ${customerLimitText[customer.id] ?? ''}',
      style: TextStyle(
        color: Colors.grey[600],
        fontSize: 13,
      ),
    ),
  ],
),

 
const SizedBox(
  height: 20,
),
            

  Row(
  children: [

    Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.blue.withValues(alpha: 0.06),
          borderRadius:
              BorderRadius.circular(16),
        ),
        child: Column(
          children: [

            const Icon(
              Icons.credit_card,
              color: Colors.blue,
            ),

            const SizedBox(height: 8),

            SizedBox(
  height: 50,
  child: Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        customerLimitText[
                customer.id] ??
            '',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    ),
  ),
),

            const SizedBox(height: 4),

            const Text(
              'Credit Limit',
              style: TextStyle(
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    ),

    const SizedBox(width: 12),

   Expanded(
  child: Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 16,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      border: Border.all(
        color: Colors.red.withValues(
          alpha: 0.12,
        ),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(
            alpha: 0.03,
          ),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
        child: Column(
          children: [

            const Icon(
              Icons.payments,
              color: Colors.red,
            ),

            const SizedBox(height: 8),

            Text(
              customerOutstandingText[
                      customer.id] ??
                  '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 4),

            const Text(
              'Outstanding',
              style: TextStyle(
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    ),
  ],
),

const SizedBox(height: 20),

//////////////////////////////////////////////////
// ACTIONS
//////////////////////////////////////////////////

Column(
  children: [
    Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomerProfileScreen(
                    customer: customer,
                  ),
                ),
              );

              await loadCustomers();

              if (mounted) {
                setState(() {});
              }
            },
            icon: const Icon(Icons.person),
            label: const Text('Profile'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 50),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
  child: ElevatedButton.icon(
    onPressed: () {
      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (_) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.payments),
                  title: const Text('Receive Payment'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: const Text('Customer Statement'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.credit_score),
                  title: const Text('Credit Profile'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                const Divider(),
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

                    if (customer.isBlocked) {
                      await CustomerControlService.unblockCustomer(
                        customerId: customer.id,
                        role: widget.currentRole,
                        context: context,
                      );
                    } else {
                      await CustomerControlService.blockCustomer(
                        customerId: customer.id,
                        role: widget.currentRole,
                        context: context,
                      );
                    }

                    await loadCustomers();

                    if (mounted) {
                      setState(() {});
                    }
                  },
                ),
              ],
            ),
          );
        },
      );
    },
      icon: const Icon(Icons.settings),
    label: const Text('Control'),
    style: ElevatedButton.styleFrom(
      minimumSize: const Size(0, 50),
    ),
  ), // closes ElevatedButton.icon
), // closes Expanded

      ], // Row children
    ), // Row
  ], // Actions Column children
), // Actions Column

      ], // Card Column children
    ), // Column
  ), // Padding
); // Card

   },
),
              ], // ListView children
            ),
      ),
    );
}

@override
void dispose() {
  searchController.dispose();
  super.dispose();
}
}