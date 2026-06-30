import 'dart:io';

import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/product_model.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/product_service.dart';

//////////////////////////////////////////////////
// CATEGORY
//////////////////////////////////////////////////

import '../../categories/models/category_model.dart';

import '../../categories/services/category_service.dart';

//////////////////////////////////////////////////
// SUPPLIER
//////////////////////////////////////////////////

import '../../suppliers/models/supplier_model.dart';

import '../../suppliers/services/supplier_service.dart';

//////////////////////////////////////////////////
// BARCODE
//////////////////////////////////////////////////

import 'barcode_scanner_screen.dart';

class EditProductScreen
    extends StatefulWidget {
  final ProductModel product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<EditProductScreen>
      createState() =>
          _EditProductScreenState();
}

class _EditProductScreenState
    extends State<EditProductScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  late TextEditingController
      nameController;

  late TextEditingController
      barcodeController;

  late TextEditingController
      costPriceController;

  late TextEditingController
      sellingPriceController;

  late TextEditingController
      stockController;

  late TextEditingController
      minStockController;

  late TextEditingController
      expiryDateController;

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<CategoryModel> categories =
      [];

  List<SupplierModel> suppliers =
      [];

  //////////////////////////////////////////////////
  // SELECTED
  //////////////////////////////////////////////////

  String selectedCategory = '';

  String selectedSupplier = '';

  //////////////////////////////////////////////////
  // IMAGE
  //////////////////////////////////////////////////

  final ImagePicker picker =
      ImagePicker();

  String imagePath = '';

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool isLoading = true;

  bool isSaving = false;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    initializeData();
  }

  //////////////////////////////////////////////////
  // INITIALIZE
  //////////////////////////////////////////////////

  Future<void>
      initializeData() async {
    final product =
        widget.product;

    //////////////////////////////////////////////////
    // CONTROLLERS
    //////////////////////////////////////////////////

    nameController =
        TextEditingController(
      text: product.name,
    );

    barcodeController =
        TextEditingController(
      text: product.barcode,
    );

    costPriceController =
        TextEditingController(
      text:
          product.costPrice
              .toString(),
    );

    sellingPriceController =
        TextEditingController(
      text:
          product.sellingPrice
              .toString(),
    );

    stockController =
        TextEditingController(
      text:
          product.stock
              .toString(),
    );

    minStockController =
        TextEditingController(
      text:
          product.minStock
              .toString(),
    );

    //////////////////////////////////////////////////
    // EXPIRY DATE
    //////////////////////////////////////////////////

    expiryDateController =
        TextEditingController(
      text:
          product.expiryDate !=
                  null
              ? product
                  .expiryDate!
                  .toString()
                  .split(' ')
                  .first
              : '',
    );

    //////////////////////////////////////////////////
    // IMAGE
    //////////////////////////////////////////////////

    imagePath =
        product.imagePath;

    //////////////////////////////////////////////////
    // LOAD DATA
    //////////////////////////////////////////////////

    try {
      final loadedCategories =
          await CategoryService
              .getCategories();

      final loadedSuppliers =
          await SupplierService
              .getSuppliers();

      if (!mounted) {
        return;
      }

      setState(() {
        categories =
            loadedCategories;

        suppliers =
            loadedSuppliers;

        selectedCategory =
            product.category;

        selectedSupplier =
            product.supplier;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Initialize error: $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });
    }
  }

  //////////////////////////////////////////////////
  // CAMERA IMAGE
  //////////////////////////////////////////////////

  Future<void>
      pickCameraImage() async {
    try {
      final image =
          await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image == null) {
        return;
      }

      setState(() {
        imagePath = image.path;
      });
    } catch (e) {
      debugPrint(
        'Camera error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // GALLERY IMAGE
  //////////////////////////////////////////////////

  Future<void>
      pickGalleryImage() async {
    try {
      final image =
          await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) {
        return;
      }

      setState(() {
        imagePath = image.path;
      });
    } catch (e) {
      debugPrint(
        'Gallery error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // SCAN BARCODE
  //////////////////////////////////////////////////

  Future<void> scanBarcode() async {
    final result =
        await Navigator.push(
      context,

      MaterialPageRoute(
        builder:
            (_) =>
                const BarcodeScannerScreen(),
      ),
    );

    if (result == null) {
      return;
    }

    barcodeController.text =
        result.toString();
  }

  //////////////////////////////////////////////////
  // PICK DATE
  //////////////////////////////////////////////////

  Future<void>
      pickExpiryDate() async {
    final date =
        await showDatePicker(
      context: context,

      initialDate:
          DateTime.now(),

      firstDate:
          DateTime.now(),

      lastDate:
          DateTime(2100),
    );

    if (date == null) {
      return;
    }

    expiryDateController.text =
        date
            .toIso8601String()
            .split('T')
            .first;
  }

  //////////////////////////////////////////////////
  // UPDATE PRODUCT
  //////////////////////////////////////////////////

  Future<void>
      updateProduct() async {
    //////////////////////////////////////////////////
    // VALIDATION
    //////////////////////////////////////////////////

    if (nameController.text
        .trim()
        .isEmpty) {
      showMessage(
        'Enter product name',
      );

      return;
    }

    if (selectedCategory
        .isEmpty) {
      showMessage(
        'Select category',
      );

      return;
    }

    if (selectedSupplier
        .isEmpty) {
      showMessage(
        'Select supplier',
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      //////////////////////////////////////////////////
      // PARSE EXPIRY
      //////////////////////////////////////////////////

      DateTime? expiryDate;

      if (expiryDateController
          .text
          .trim()
          .isNotEmpty) {
        expiryDate =
            DateTime.tryParse(
          expiryDateController
              .text
              .trim(),
        );
      }

      //////////////////////////////////////////////////
      // PRODUCT
      //////////////////////////////////////////////////

      final updatedProduct =
          ProductModel(
        //////////////////////////////////////////////////
        // ID
        //////////////////////////////////////////////////

        id: widget.product.id,

        //////////////////////////////////////////////////
        // BASIC
        //////////////////////////////////////////////////

        name:
            nameController.text
                .trim(),

        barcode:
            barcodeController.text
                .trim(),

        category:
            selectedCategory,

        supplier:
            selectedSupplier,

        //////////////////////////////////////////////////
        // PRICING
        //////////////////////////////////////////////////

        costPrice:
            double.tryParse(
                  costPriceController
                      .text,
                ) ??
                0,

        sellingPrice:
            double.tryParse(
                  sellingPriceController
                      .text,
                ) ??
                0,

        //////////////////////////////////////////////////
        // STOCK
        //////////////////////////////////////////////////

        stock:
            int.tryParse(
                  stockController
                      .text,
                ) ??
                0,

        minStock:
            int.tryParse(
                  minStockController
                      .text,
                ) ??
                0,

        //////////////////////////////////////////////////
        // EXPIRY
        //////////////////////////////////////////////////

        expiryDate:
            expiryDate,

        //////////////////////////////////////////////////
        // IMAGE
        //////////////////////////////////////////////////

        imagePath: imagePath,

        //////////////////////////////////////////////////
        // STATUS
        //////////////////////////////////////////////////

        isActive:
            widget.product
                .isActive,

        //////////////////////////////////////////////////
        // AUDIT
        //////////////////////////////////////////////////

        createdBy:
            widget.product
                .createdBy,

        //////////////////////////////////////////////////
        // DATES
        //////////////////////////////////////////////////

        createdAt:
            widget.product
                .createdAt,

        updatedAt:
            DateTime.now(),
      );

      //////////////////////////////////////////////////
      // SAVE
      //////////////////////////////////////////////////

      await ProductService
          .updateProduct(
        updatedProduct,
      );

      if (!mounted) {
        return;
      }

      showMessage(
        'Product updated successfully',
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      showMessage(
        e.toString(),
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isSaving = false;
    });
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
        content: Text(
          message,
        ),
      ),
    );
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

    Widget? suffixIcon,

    bool readOnly = false,

    VoidCallback? onTap,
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

        readOnly: readOnly,

        onTap: onTap,

        decoration:
            InputDecoration(
          labelText: label,

          prefixIcon: Icon(
            icon,
          ),

          suffixIcon: suffixIcon,

          filled: true,

          fillColor: Colors.white,

          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              22,
            ),

            borderSide:
                BorderSide.none,
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // DROPDOWN
  //////////////////////////////////////////////////

  Widget buildDropdownCard({
    required String title,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?>
        onChanged,
  }) {
    final uniqueItems =
        items.toSet().toList();

    final safeValue =
        uniqueItems.contains(value)
            ? value
            : null;

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          22,
        ),
      ),

      child:
          DropdownButtonFormField<
              String>(
        initialValue: safeValue,

        isExpanded: true,

        decoration:
            InputDecoration(
          labelText: title,

          prefixIcon: Icon(
            icon,

            color:
                AppColors.primary,
          ),

          border:
              InputBorder.none,
        ),

        items:
            uniqueItems.map((
          item,
        ) {
          return DropdownMenuItem<
              String>(
            value: item,

            child: Text(
              item,

              overflow:
                  TextOverflow
                      .ellipsis,
            ),
          );
        }).toList(),

        onChanged: onChanged,
      ),
    );
  }

  //////////////////////////////////////////////////
  // IMAGE CARD
  //////////////////////////////////////////////////

  Widget buildImageCard() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(
        24,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          30,
        ),
      ),

      child: Column(
        children: [
          //////////////////////////////////////////////////
          // IMAGE
          //////////////////////////////////////////////////

          Container(
            width: 150,
            height: 150,

            decoration:
                BoxDecoration(
              color:
                  AppColors.primary
                      .withValues(alpha:
                0.08,
              ),

              shape: BoxShape.circle,

              image:
                  imagePath
                              .isNotEmpty &&
                          File(
                            imagePath,
                          ).existsSync()
                      ? DecorationImage(
                          image:
                              FileImage(
                            File(
                              imagePath,
                            ),
                          ),

                          fit: BoxFit.cover,
                        )
                      : null,
            ),

            child:
                imagePath.isEmpty
                    ? const Icon(
                        Icons.inventory_2,

                        size: 70,

                        color:
                            AppColors
                                .primary,
                      )
                    : null,
          ),

          const SizedBox(
            height: 24,
          ),

          //////////////////////////////////////////////////
          // BUTTONS
          //////////////////////////////////////////////////

          Row(
            children: [
              Expanded(
                child:
                    ElevatedButton.icon(
                  onPressed:
                      pickCameraImage,

                  icon: const Icon(
                    Icons.camera_alt,
                  ),

                  label:
                      const Text(
                    'Camera',
                  ),

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        AppColors
                            .primary,

                    foregroundColor:
                        Colors.white,

                    minimumSize:
                        const Size(
                      0,
                      58,
                    ),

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
                width: 16,
              ),

              Expanded(
                child:
                    ElevatedButton.icon(
                  onPressed:
                      pickGalleryImage,

                  icon: const Icon(
                    Icons.photo,
                  ),

                  label:
                      const Text(
                    'Gallery',
                  ),

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.black87,

                    foregroundColor:
                        Colors.white,

                    minimumSize:
                        const Size(
                      0,
                      58,
                    ),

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
            ],
          ),
        ],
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
          'Edit Product',
        ),

        centerTitle: true,
      ),

      body:
          isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
              : SafeArea(
                  child:
                      SingleChildScrollView(
                    padding:
                        const EdgeInsets.all(
                      20,
                    ),

                    child: Column(
                      children: [
                        buildImageCard(),

                        const SizedBox(
                          height: 24,
                        ),

                        buildInputField(
                          controller:
                              nameController,

                          label:
                              'Product Name',

                          icon:
                              Icons.inventory,
                        ),

                        buildInputField(
                          controller:
                              barcodeController,

                          label:
                              'Barcode',

                          icon:
                              Icons.qr_code,

                          suffixIcon:
                              IconButton(
                            onPressed:
                                scanBarcode,

                            icon:
                                const Icon(
                              Icons.camera_alt,
                            ),
                          ),
                        ),

                        if (categories
                            .isNotEmpty)
                          buildDropdownCard(
                            title:
                                'Category',

                            icon:
                                Icons.category,

                            value:
                                selectedCategory,

                            items:
                                categories
                                    .map(
                                      (
                                        e,
                                      ) =>
                                          e.name,
                                    )
                                    .toList(),

                            onChanged:
                                (value) {
                              setState(() {
                                selectedCategory =
                                    value!;
                              });
                            },
                          ),

                        if (suppliers
                            .isNotEmpty)
                          buildDropdownCard(
                            title:
                                'Supplier',

                            icon: Icons
                                .local_shipping,

                            value:
                                selectedSupplier,

                            items:
                                suppliers
                                    .map(
                                      (
                                        e,
                                      ) =>
                                          e.name,
                                    )
                                    .toList(),

                            onChanged:
                                (value) {
                              setState(() {
                                selectedSupplier =
                                    value!;
                              });
                            },
                          ),

                        buildInputField(
                          controller:
                              expiryDateController,

                          label:
                              'Expiry Date',

                          icon:
                              Icons.calendar_month,

                          readOnly: true,

                          onTap:
                              pickExpiryDate,

                          suffixIcon:
                              IconButton(
                            onPressed:
                                pickExpiryDate,

                            icon:
                                const Icon(
                              Icons.date_range,
                            ),
                          ),
                        ),

                        buildInputField(
                          controller:
                              costPriceController,

                          label:
                              'Cost Price',

                          icon:
                              Icons.attach_money,

                          keyboardType:
                              TextInputType.number,
                        ),

                        buildInputField(
                          controller:
                              sellingPriceController,

                          label:
                              'Selling Price',

                          icon:
                              Icons.sell,

                          keyboardType:
                              TextInputType.number,
                        ),

                        buildInputField(
                          controller:
                              stockController,

                          label:
                              'Current Stock',

                          icon:
                              Icons.storage,

                          keyboardType:
                              TextInputType.number,
                        ),

                        buildInputField(
                          controller:
                              minStockController,

                          label:
                              'Minimum Stock Alert',

                          icon:
                              Icons.warning,

                          keyboardType:
                              TextInputType.number,
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        //////////////////////////////////////////////////
                        // UPDATE BUTTON
                        //////////////////////////////////////////////////

                        SizedBox(
                          width:
                              double.infinity,

                          height: 60,

                          child:
                              ElevatedButton.icon(
                            onPressed:
                                isSaving
                                    ? null
                                    : updateProduct,

                            icon:
                                isSaving
                                    ? const SizedBox(
                                        width:
                                            22,
                                        height:
                                            22,

                                        child:
                                            CircularProgressIndicator(
                                          color:
                                              Colors.white,

                                          strokeWidth:
                                              2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.save,
                                      ),

                            label: Text(
                              isSaving
                                  ? 'UPDATING...'
                                  : 'UPDATE PRODUCT',

                              style:
                                  const TextStyle(
                                fontSize:
                                    18,

                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppColors.primary,

                              foregroundColor:
                                  Colors.white,

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  22,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    nameController.dispose();

    barcodeController.dispose();

    costPriceController.dispose();

    sellingPriceController.dispose();

    stockController.dispose();

    minStockController.dispose();

    expiryDateController.dispose();

    super.dispose();
  }
}