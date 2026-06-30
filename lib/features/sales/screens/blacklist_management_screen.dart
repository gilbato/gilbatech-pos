import 'package:flutter/material.dart';

import '../models/customer_blacklist_model.dart';
import '../services/customer_blacklist_service.dart';

class BlacklistManagementScreen
    extends StatefulWidget {

  const BlacklistManagementScreen({
    super.key,
  });

  @override
  State<BlacklistManagementScreen>
      createState() =>
          _BlacklistManagementScreenState();
}

class _BlacklistManagementScreenState
    extends State<
        BlacklistManagementScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final CustomerBlacklistService
      _service =
      CustomerBlacklistService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = true;

  List<CustomerBlacklistModel>
      blacklists = [];

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData()
  async {

    try {

      final result =
          await _service
              .getActiveBlacklists();

      if (!mounted) {
        return;
      }

      setState(() {
        blacklists = result;
      });

    } finally {

      if (mounted) {

        setState(() {
          loading = false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // REMOVE
  //////////////////////////////////////////////////

  Future<void>
      removeCustomer(
    CustomerBlacklistModel customer,
  ) async {

    await _service
        .removeBlacklist(
      customer.customerPhone,
    );

    await loadData();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      const SnackBar(
        content: Text(
          'Customer removed from blacklist',
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // ADD CUSTOMER
  //////////////////////////////////////////////////

  Future<void>
      addBlacklist()
  async {

    final nameController =
        TextEditingController();

    final phoneController =
        TextEditingController();

    final reasonController =
        TextEditingController();

    bool permanent = true;

    final result =
        await showDialog<bool>(
      context: context,
      builder: (_) {

        return StatefulBuilder(

          builder:
              (
            context,
            setState,
          ) {

            return AlertDialog(

              title:
                  const Text(
                'Blacklist Customer',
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
                            'Customer Name',
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    TextField(
                      controller:
                          phoneController,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Phone',
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    TextField(
                      controller:
                          reasonController,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Reason',
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    SwitchListTile(

                      value:
                          permanent,

                      title:
                          const Text(
                        'Permanent',
                      ),

                      onChanged:
                          (value) {

                        setState(() {
                          permanent =
                              value;
                        });
                      },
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
                  onPressed: () async {

                    await _service
                        .blacklistCustomer(

                      customerPhone:
                          phoneController
                              .text,

                      customerName:
                          nameController
                              .text,

                      reason:
                          reasonController
                              .text,

                      createdBy:
                          'Manager',

                      permanent:
                          permanent,
                    );

                    if (context.mounted) {

                      Navigator.pop(
                        context,
                        true,
                      );
                    }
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
      },
    );

    if (result == true) {

      await loadData();
    }
  }

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    loadData();
  }

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Blacklist Management',
        ),
      ),

      floatingActionButton:
          FloatingActionButton(

        onPressed:
            addBlacklist,

        child: const Icon(
          Icons.add,
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : blacklists.isEmpty

              ? const Center(
                  child: Text(
                    'No blacklisted customers',
                  ),
                )

              : RefreshIndicator(

                  onRefresh:
                      loadData,

                  child: ListView.builder(

                    itemCount:
                        blacklists.length,

                    itemBuilder:
                        (
                      context,
                      index,
                    ) {

                      final customer =
                          blacklists[index];

                      return Card(

                        margin:
                            const EdgeInsets.all(
                          8,
                        ),

                        child: ListTile(

                          leading:
                              const Icon(
                            Icons.block,
                          ),

                          title: Text(
                            customer
                                .customerName,
                          ),

                          subtitle:
                              Column(

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              Text(
                                customer
                                    .customerPhone,
                              ),

                              Text(
                                customer
                                    .reason,
                              ),

                              Text(
                                customer
                                        .permanent
                                    ? 'Permanent'
                                    : 'Temporary',
                              ),
                            ],
                          ),

                          trailing:
                              IconButton(

                            icon:
                                const Icon(
                              Icons.delete,
                            ),

                            onPressed: () {

                              removeCustomer(
                                customer,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}