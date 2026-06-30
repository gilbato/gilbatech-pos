import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/customer_service.dart';

class CustomerBlacklistScreen
    extends StatefulWidget {
  const CustomerBlacklistScreen({
    super.key,
  });

  @override
  State<CustomerBlacklistScreen>
      createState() =>
          _CustomerBlacklistScreenState();
}

class _CustomerBlacklistScreenState
    extends State<CustomerBlacklistScreen> {
  final searchController =
      TextEditingController();

  List<CustomerModel>
      blacklistedCustomers = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    final customers =
        await CustomerService.getCustomers();

    if (!mounted) return;

    setState(() {
      blacklistedCustomers =
          customers
              .where(
                (customer) =>
                    customer.isBlocked,
              )
              .toList();

      isLoading = false;
    });
  }

  Future<void> unBlacklistCustomer(
    CustomerModel customer,
  ) async {
    await CustomerService
        .unblacklistCustomer(
      customer.id,
    );

    await loadCustomers();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          '${customer.fullName} unblocked successfully',
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final query =
        searchController.text
            .trim()
            .toLowerCase();

    final filteredCustomers =
        blacklistedCustomers.where(
      (customer) {
        return customer.fullName
                .toLowerCase()
                .contains(query) ||
            customer.customerCode
                .toLowerCase()
                .contains(query) ||
            customer.phoneNumber
                .toLowerCase()
                .contains(query);
      },
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Customer Blacklist',
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh:
                  loadCustomers,

              child: Column(
                children: [
                  //////////////////////////////////////////////////
                  // SEARCH
                  //////////////////////////////////////////////////

                  Padding(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    child: TextField(
                      controller:
                          searchController,

                      onChanged: (_) {
                        setState(() {});
                      },

                      decoration:
                          InputDecoration(
                        hintText:
                            'Search blocked customers...',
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
                  ),

                  //////////////////////////////////////////////////
                  // SUMMARY
                  //////////////////////////////////////////////////

                  Padding(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),

                    child: Card(
                      child: ListTile(
                        leading:
                            const CircleAvatar(
                          child: Icon(
                            Icons.block,
                          ),
                        ),

                        title: const Text(
                          'Blocked Customers',
                        ),

                        trailing: Text(
                          filteredCustomers
                              .length
                              .toString(),
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  //////////////////////////////////////////////////
                  // LIST
                  //////////////////////////////////////////////////

                  Expanded(
                    child:
                        filteredCustomers
                                .isEmpty
                            ? const Center(
                                child: Text(
                                  'No blocked customers found',
                                ),
                              )
                            : ListView.builder(
                                itemCount:
                                    filteredCustomers
                                        .length,

                                itemBuilder:
                                    (
                                  context,
                                  index,
                                ) {
                                  final customer =
                                      filteredCustomers[
                                          index];

                                  return Card(
                                    margin:
                                        const EdgeInsets.symmetric(
                                      horizontal:
                                          16,
                                      vertical:
                                          6,
                                    ),

                                    child:
                                        ListTile(
                                      leading:
                                          CircleAvatar(
                                        child:
                                            Text(
                                          customer
                                              .fullName[0]
                                              .toUpperCase(),
                                        ),
                                      ),

                                      title:
                                          Text(
                                        customer
                                            .fullName,
                                      ),

                                      subtitle:
                                          Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,

                                        children: [
                                          Text(
                                            customer
                                                .customerCode,
                                          ),

                                          Text(
                                            customer
                                                .phoneNumber,
                                          ),

                                          Text(
                                            'Risk Score: ${customer.riskScore.toStringAsFixed(0)}',
                                          ),

                                          Text(
                                            'Outstanding: ${customer.outstandingBalance.toStringAsFixed(2)}',
                                          ),
                                        ],
                                      ),

                                      trailing:
                                          PopupMenuButton<
                                              String>(
                                        onSelected:
                                            (
                                          value,
                                        ) async {
                                          if (value ==
                                              'unblock') {
                                            await unBlacklistCustomer(
                                              customer,
                                            );
                                          }
                                        },

                                        itemBuilder:
                                            (
                                          context,
                                        ) =>
                                                [
                                          const PopupMenuItem(
                                            value:
                                                'unblock',
                                            child:
                                                Text(
                                              'Unblock Customer',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
    );
  }
}