import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/customer_activity_model.dart';
import '../services/customer_activity_service.dart';
import '../../../shared/utils/currency_helper.dart';

class CustomerActivityScreen
    extends StatefulWidget {
  final String customerId;
  final String customerName;

  const CustomerActivityScreen({
    super.key,
    required this.customerId,
    required this.customerName,
  });

  @override
  State<CustomerActivityScreen>
      createState() =>
          _CustomerActivityScreenState();
}

class _CustomerActivityScreenState
    extends State<CustomerActivityScreen> {
  List<CustomerActivityModel>
      activities = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadActivities();
  }

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadActivities() async {

  debugPrint(
    'LOADING FOR CUSTOMER: ${widget.customerId}',
  );

  final data =
      await CustomerActivityService
          .getCustomerActivities(
    widget.customerId,
  );

  debugPrint(
    'ACTIVITIES FOUND: ${data.length}',
  );

  if (!mounted) return;

  setState(() {
    activities = data;
    loading = false;
  });
}


  //////////////////////////////////////////////////
// ICON
//////////////////////////////////////////////////

IconData getActivityIcon(
  String type,
) {
  switch (type) {
    case 'PAYMENT':
      return Icons.payments;

    case 'PAYMENT_DELETED':
      return Icons.money_off;

    case 'PAYMENT_REVERSED':
      return Icons.undo;

    case 'CREDIT_SALE':
      return Icons.credit_score;

    case 'CREDIT_LIMIT_CHANGED':
      return Icons.account_balance_wallet;

    case 'CREDIT_LIMIT_APPROVED':
      return Icons.verified_user;

    case 'CREDIT_APPROVAL':
      return Icons.verified;

    case 'CREDIT_REJECTED':
      return Icons.cancel;

    case 'CREDIT_RECOVERED':
      return Icons.attach_money;

    case 'CREDIT_WRITTEN_OFF':
      return Icons.remove_circle;

    case 'BLOCKED':
      return Icons.block;

    case 'UNBLOCKED':
      return Icons.lock_open;

    case 'ACTIVATED':
      return Icons.check_circle;

    case 'DEACTIVATED':
      return Icons.pause_circle;

    case 'CUSTOMER_CREATED':
      return Icons.person_add;

    case 'CUSTOMER_DELETED':
      return Icons.delete;

    case 'PROFILE_UPDATED':
      return Icons.edit;

    case 'PHONE_CHANGED':
      return Icons.phone;

    case 'ADDRESS_CHANGED':
      return Icons.location_on;

    case 'EMAIL_CHANGED':
      return Icons.email;

    case 'MANAGER_APPROVAL':
      return Icons.admin_panel_settings;

    case 'MANAGER_OVERRIDE':
      return Icons.gavel;

    case 'MANAGER_PIN_VERIFIED':
      return Icons.password;

    case 'WALLET_CREATED':
      return Icons.account_balance_wallet;

    case 'WALLET_DEPOSIT':
      return Icons.savings;

    case 'WALLET_PURCHASE':
      return Icons.shopping_cart;

    case 'WALLET_REFUND':
      return Icons.undo;

    case 'WALLET_ADJUSTMENT':
      return Icons.tune;

    case 'NOTE_ADDED':
      return Icons.note_add;

    case 'REMINDER_ADDED':
      return Icons.notifications;

    case 'IMPORTED':
      return Icons.upload_file;

    case 'EXPORTED':
      return Icons.download;

    default:
      return Icons.history;
  }
}

  //////////////////////////////////////////////////
// COLOR
//////////////////////////////////////////////////

Color getActivityColor(
  String type,
) {
  switch (type) {
    case 'PAYMENT':
      return Colors.green;

    case 'PAYMENT_DELETED':
      return Colors.red;

    case 'PAYMENT_REVERSED':
      return Colors.orange;

    case 'CREDIT_SALE':
      return Colors.orange;

    case 'CREDIT_LIMIT_CHANGED':
      return Colors.purple;

    case 'CREDIT_LIMIT_APPROVED':
      return Colors.green;

    case 'CREDIT_APPROVAL':
      return Colors.green;

    case 'CREDIT_REJECTED':
      return Colors.red;

    case 'CREDIT_RECOVERED':
      return Colors.green;

    case 'CREDIT_WRITTEN_OFF':
      return Colors.red;

    case 'BLOCKED':
      return Colors.red;

    case 'UNBLOCKED':
      return Colors.blue;

    case 'ACTIVATED':
      return Colors.green;

    case 'DEACTIVATED':
      return Colors.grey;

    case 'CUSTOMER_CREATED':
      return Colors.green;

    case 'CUSTOMER_DELETED':
      return Colors.red;

    case 'PROFILE_UPDATED':
      return Colors.indigo;

    case 'PHONE_CHANGED':
      return Colors.blue;

    case 'ADDRESS_CHANGED':
      return Colors.teal;

    case 'EMAIL_CHANGED':
      return Colors.indigo;

    case 'MANAGER_APPROVAL':
      return Colors.deepPurple;

    case 'MANAGER_OVERRIDE':
      return Colors.brown;

    case 'MANAGER_PIN_VERIFIED':
      return Colors.deepPurple;

    case 'WALLET_CREATED':
      return Colors.teal;

    case 'WALLET_DEPOSIT':
      return Colors.green;

    case 'WALLET_PURCHASE':
      return Colors.orange;

    case 'WALLET_REFUND':
      return Colors.blue;

    case 'WALLET_ADJUSTMENT':
      return Colors.amber;

    case 'NOTE_ADDED':
      return Colors.indigo;

    case 'REMINDER_ADDED':
      return Colors.deepOrange;

    case 'IMPORTED':
      return Colors.blue;

    case 'EXPORTED':
      return Colors.teal;

    default:
      return Colors.grey;
  }
}

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.customerName} Activity',
        ),
      ),
      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : activities.isEmpty
              ? const Center(
                  child: Text(
                    'No activity found',
                  ),
                )
              : ListView.builder(
                  padding:
                      const EdgeInsets.all(
                    16,
                  ),
                  itemCount:
                      activities.length,
                  itemBuilder:
                      (_, index) {
                    final activity =
                        activities[index];

                    return Card(
  margin: const EdgeInsets.only(
    bottom: 12,
  ),
  child: Padding(
    padding: const EdgeInsets.all(
      16,
    ),
    child: Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        //////////////////////////////////////////////////
        // ICON
        //////////////////////////////////////////////////

        CircleAvatar(
          radius: 26,
          backgroundColor:
              getActivityColor(
            activity.type,
          ).withValues(
            alpha: 0.1,
          ),
          child: Icon(
            getActivityIcon(
              activity.type,
            ),
            color:
                getActivityColor(
              activity.type,
            ),
          ),
        ),

        const SizedBox(
          width: 16,
        ),

        //////////////////////////////////////////////////
        // CONTENT
        //////////////////////////////////////////////////

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              //////////////////////////////////////////////////
              // TITLE + AMOUNT
              //////////////////////////////////////////////////

              Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                 Expanded(
  child: Text(
    activity.title,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  ),
),

                  if (activity.amount > 0)
                    FutureBuilder<String>(
                      future:
                          CurrencyHelper.money(
                        activity.amount,
                      ),
                      builder: (
                        context,
                        snapshot,
                      ) {
                        return Text(
                          snapshot.data ?? '',
                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 18,
                            color:
                                getActivityColor(
                              activity.type,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),

              const SizedBox(
                height: 6,
              ),

              //////////////////////////////////////////////////
              // DESCRIPTION
              //////////////////////////////////////////////////

              Text(
                activity.description,
              ),
              const SizedBox(height: 8),

const Divider(),

const SizedBox(height: 4),

              const SizedBox(
                height: 8,
              ),
    //////////////////////////////////////////////////
    // CREDIT AUDIT DETAILS
    //////////////////////////////////////////////////

    if (activity.approvedBy != null)
      Padding(
        padding:
            const EdgeInsets.only(
          top: 4,
        ),
        child: Text(
          'Approved By: ${activity.approvedBy}',
          style:
              const TextStyle(
            fontSize: 12,
          ),
        ),
      ),

    if (activity.receiptNumber != null)
      Text(
        'Receipt: ${activity.receiptNumber}',
        style:
            const TextStyle(
          fontSize: 12,
        ),
      ),

  
    if (activity.riskLevel != null)
  Container(
    margin: const EdgeInsets.only(
      top: 4,
      bottom: 4,
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 4,
    ),
    decoration: BoxDecoration(
      color: activity.riskLevel == 'HIGH'
          ? Colors.red.withValues(
              alpha: 0.1,
            )
          : activity.riskLevel == 'MEDIUM'
              ? Colors.orange.withValues(
                  alpha: 0.1,
                )
              : Colors.green.withValues(
                  alpha: 0.1,
                ),
      borderRadius:
          BorderRadius.circular(
        20,
      ),
    ),
    child: Text(
      '${activity.riskLevel} RISK',
      style: TextStyle(
        fontSize: 11,
        fontWeight:
            FontWeight.w700,
        color:
            activity.riskLevel ==
                    'HIGH'
                ? Colors.red
                : activity.riskLevel ==
                        'MEDIUM'
                    ? Colors.orange
                    : Colors.green,
      ),
    ),
  ),

    if (activity.dueDate != null)
      Text(
        'Due Date: '
        '${DateFormat('dd MMM yyyy').format(activity.dueDate!)}',
        style:
            const TextStyle(
          fontSize: 12,
        ),
      ),

  //////////////////////////////////////////////////
// OUTSTANDING MOVEMENT
//////////////////////////////////////////////////

if (
  activity.outstandingBefore != null &&
  activity.outstandingAfter != null
)
  FutureBuilder<List<String>>(
    future: Future.wait([
      CurrencyHelper.money(
        activity.outstandingBefore!,
      ),
      CurrencyHelper.money(
        activity.outstandingAfter!,
      ),
    ]),
    builder: (
      context,
      snapshot,
    ) {
      if (!snapshot.hasData) {
        return const SizedBox();
      }

      return Text(
        'Outstanding: '
        '${snapshot.data![0]} → '
        '${snapshot.data![1]}',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      );
    },
  ),

    //////////////////////////////////////////////////
    // CREDIT LIMIT
    //////////////////////////////////////////////////

    if (activity.creditLimit != null)
      FutureBuilder<String>(
        future:
            CurrencyHelper.money(
          activity.creditLimit!,
        ),
        builder: (
          context,
          snapshot,
        ) {
          return Text(
            'Credit Limit: '
            '${snapshot.data ?? ''}',
            style:
                const TextStyle(
              fontSize: 12,
            ),
          );
        },
      ),

    const SizedBox(
      height: 6,
    ),

    //////////////////////////////////////////////////
    // DATE
    //////////////////////////////////////////////////

    Text(
  DateFormat(
    'dd MMM yyyy • HH:mm',
  ).format(
    activity.createdAt,
  ),
  style: TextStyle(
    fontSize: 12,
    color: Colors.grey[600],
  ),
),

            ],
          ),
        ),
      ],
    ),
  ),
);
                                },
                ),
    );
  }
}