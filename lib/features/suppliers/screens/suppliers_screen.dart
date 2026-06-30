import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/supplier_model.dart';

//////////////////////////////////////////////////
// SERVICE
//////////////////////////////////////////////////

import '../services/supplier_service.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({
    super.key,
  });

  @override
  State<SuppliersScreen> createState() =>
      _SuppliersScreenState();
}

class _SuppliersScreenState
    extends State<SuppliersScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      nameController =
      TextEditingController();

  final TextEditingController
      phoneController =
      TextEditingController();

  final TextEditingController
      addressController =
      TextEditingController();

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<SupplierModel> suppliers =
      [];

  bool isLoading = true;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadSuppliers();
  }

  //////////////////////////////////////////////////
  // LOAD SUPPLIERS
  //////////////////////////////////////////////////

  Future<void>
      loadSuppliers() async {
    try {
      final data =
          await SupplierService
              .getSuppliers();

      if (!mounted) return;

      setState(() {
        suppliers = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Load supplier error: $e',
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  //////////////////////////////////////////////////
  // MESSAGE
  //////////////////////////////////////////////////

  void showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  //////////////////////////////////////////////////
  // ADD SUPPLIER
  //////////////////////////////////////////////////

  Future<void>
      addSupplier() async {
    if (nameController.text
        .trim()
        .isEmpty) {
      showMessage(
        'Enter supplier name',
      );

      return;
    }

    try {
      await SupplierService
          .addSupplier(
        name:
            nameController.text
                .trim(),

        phone:
            phoneController.text
                .trim(),

        address:
            addressController.text
                .trim(),
      );

      nameController.clear();

      phoneController.clear();

      addressController.clear();

      if (!mounted) return;

      Navigator.pop(context);

      showMessage(
        'Supplier added successfully',
      );

      loadSuppliers();
    } catch (e) {
      showMessage(e.toString());
    }
  }

  //////////////////////////////////////////////////
  // DELETE
  //////////////////////////////////////////////////

  Future<void>
      deleteSupplier(
    SupplierModel supplier,
  ) async {
    try {
      await SupplierService
          .deleteSupplier(
        supplier.id,
      );

      showMessage(
        'Supplier deleted',
      );

      loadSuppliers();
    } catch (e) {
      showMessage(e.toString());
    }
  }

  //////////////////////////////////////////////////
  // INPUT FIELD
  //////////////////////////////////////////////////

  Widget buildInputField({
    required TextEditingController
        controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType =
        TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 18,
      ),
      child: TextField(
        controller: controller,
        keyboardType:
            keyboardType,
        maxLines: maxLines,
        decoration:
            InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor:
              AppColors.background,
          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              20,
            ),
            borderSide:
                BorderSide.none,
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // SHOW ADD SHEET
  //////////////////////////////////////////////////

  void showAddSupplierSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          Colors.transparent,
      builder: (_) {
        return Padding(
          padding:
              EdgeInsets.only(
            bottom:
                MediaQuery.of(
                  context,
                ).viewInsets.bottom,
          ),
          child: Container(
            padding:
                const EdgeInsets.all(
              24,
            ),
            decoration:
                const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.only(
                topLeft:
                    Radius.circular(
                  30,
                ),
                topRight:
                    Radius.circular(
                  30,
                ),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  //////////////////////////////////////////////////
                  // TITLE
                  //////////////////////////////////////////////////

                  const Text(
                    'Add Supplier',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  //////////////////////////////////////////////////
                  // NAME
                  //////////////////////////////////////////////////

                  buildInputField(
                    controller:
                        nameController,
                    label:
                        'Supplier Name',
                    icon:
                        Icons.business,
                  ),

                  //////////////////////////////////////////////////
                  // PHONE
                  //////////////////////////////////////////////////

                  buildInputField(
                    controller:
                        phoneController,
                    label:
                        'Phone Number',
                    icon: Icons.phone,
                    keyboardType:
                        TextInputType.phone,
                  ),

                  //////////////////////////////////////////////////
                  // ADDRESS
                  //////////////////////////////////////////////////

                  buildInputField(
                    controller:
                        addressController,
                    label: 'Address',
                    icon:
                        Icons.location_on,
                    maxLines: 3,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  //////////////////////////////////////////////////
                  // BUTTON
                  //////////////////////////////////////////////////

                  SizedBox(
                    width:
                        double.infinity,
                    height: 58,
                    child:
                        ElevatedButton.icon(
                      onPressed:
                          addSupplier,
                      icon: const Icon(
                        Icons.save,
                      ),
                      label: const Text(
                        'SAVE SUPPLIER',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors
                                .primary,
                        foregroundColor:
                            Colors.white,
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  //////////////////////////////////////////////////
  // SUPPLIER CARD
  //////////////////////////////////////////////////

  Widget buildSupplierCard(
    SupplierModel supplier,
  ) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),
      padding:
          const EdgeInsets.all(
        18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black
                    .withValues(alpha:
              0.03,
            ),
            blurRadius: 6,
            offset:
                const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 70,
            height: 70,
            decoration:
                BoxDecoration(
              color:
                  AppColors.primary
                      .withValues(alpha:
                0.1,
              ),
              borderRadius:
                  BorderRadius.circular(
                20,
              ),
            ),
            child: const Icon(
              Icons.local_shipping,
              color:
                  AppColors.primary,
              size: 36,
            ),
          ),

          const SizedBox(
            width: 16,
          ),

          //////////////////////////////////////////////////
          // DETAILS
          //////////////////////////////////////////////////

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Text(
                  supplier.name,
                  style:
                      const TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                if (supplier
                    .phone
                    .isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.phone,
                        size: 16,
                        color:
                            Colors.grey,
                      ),

                      const SizedBox(
                        width: 6,
                      ),

                      Expanded(
                        child: Text(
                          supplier.phone,
                          style:
                              TextStyle(
                            color: Colors
                                .grey
                                .shade700,
                          ),
                        ),
                      ),
                    ],
                  ),

                if (supplier
                    .address
                    .isNotEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.only(
                      top: 8,
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        const Padding(
                          padding:
                              EdgeInsets.only(
                            top: 2,
                          ),
                          child: Icon(
                            Icons
                                .location_on,
                            size: 16,
                            color:
                                Colors
                                    .grey,
                          ),
                        ),

                        const SizedBox(
                          width: 6,
                        ),

                        Expanded(
                          child: Text(
                            supplier
                                .address,
                            style:
                                TextStyle(
                              color: Colors
                                  .grey
                                  .shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          //////////////////////////////////////////////////
          // DELETE
          //////////////////////////////////////////////////

          IconButton(
            onPressed: () {
              deleteSupplier(
                supplier,
              );
            },
            icon: const Icon(
              Icons.delete,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // EMPTY STATE
  //////////////////////////////////////////////////

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          24,
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children: [
            Icon(
              Icons.local_shipping,
              size: 100,
              color:
                  Colors.grey.shade400,
            ),

            const SizedBox(
              height: 20,
            ),

            Text(
              'No Suppliers Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
                color:
                    Colors.grey.shade700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              'Create suppliers for your inventory system',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
                fontSize: 16,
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
    return Scaffold(
      backgroundColor:
          AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Suppliers',
        ),
        centerTitle: true,
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed:
            showAddSupplierSheet,
        backgroundColor:
            AppColors.primary,
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'Add Supplier',
        ),
      ),

      body:
          isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
              : suppliers.isEmpty
                  ? buildEmptyState()
                  : ListView.builder(
                      padding:
                          const EdgeInsets.all(
                        20,
                      ),
                      itemCount:
                          suppliers.length,
                      itemBuilder:
                          (
                            context,
                            index,
                          ) {
                        final supplier =
                            suppliers[
                                index];

                        return buildSupplierCard(
                          supplier,
                        );
                      },
                    ),
    );
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();

    super.dispose();
  }
}