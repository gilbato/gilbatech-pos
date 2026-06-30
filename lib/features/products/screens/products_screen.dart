import 'dart:io';

import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

import '../../settings/services/currency_settings_service.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/product_model.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/product_service.dart';

//////////////////////////////////////////////////
// PRODUCT SCREENS
//////////////////////////////////////////////////

import 'add_product_screen.dart';

import 'edit_product_screen.dart';

//////////////////////////////////////////////////
// CATEGORY & SUPPLIER
//////////////////////////////////////////////////

import '../../categories/screens/categories_screen.dart';

import '../../suppliers/screens/suppliers_screen.dart';

class ProductsScreen
    extends StatefulWidget {
  const ProductsScreen({
    super.key,
  });

  @override
  State<ProductsScreen>
      createState() =>
          _ProductsScreenState();
}

class _ProductsScreenState
    extends State<ProductsScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      searchController =
      TextEditingController();

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<ProductModel> products =
      [];

  bool isLoading = true;

  int lowStockCount = 0;

  int expiredCount = 0;

  double stockValue = 0;

  double totalProfit = 0;

  //////////////////////////////////////////////////
  // SETTINGS
  //////////////////////////////////////////////////

  String currencySymbol =
      'TSh';

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadProducts();
  }

  //////////////////////////////////////////////////
  // FORMAT MONEY
  //////////////////////////////////////////////////

  String formatMoney(
    double amount,
  ) {
    final formatter =
        NumberFormat(
      '#,##0.00',
    );

    return '$currencySymbol ${formatter.format(amount)}';
  }

  //////////////////////////////////////////////////
  // FORMAT DATE
  //////////////////////////////////////////////////

  String formatDate(
    DateTime? date,
  ) {
    if (date == null) {
      return 'No expiry';
    }

    return date
        .toString()
        .split(' ')
        .first;
  }

  //////////////////////////////////////////////////
  // EXPIRED
  //////////////////////////////////////////////////

  bool isExpired(
    DateTime? expiryDate,
  ) {
    if (expiryDate == null) {
      return false;
    }

    return expiryDate.isBefore(
      DateTime.now(),
    );
  }

  //////////////////////////////////////////////////
  // LOAD PRODUCTS
  //////////////////////////////////////////////////

  Future<void>
      loadProducts() async {
    try {
      setState(() {
        isLoading = true;
      });

      final loadedProducts =
          await ProductService
              .getProducts();

      final lowStockProducts =
          await ProductService
              .getLowStockProducts();

      final totalStockValue =
          await ProductService
              .getTotalStockValue();

      final totalStockProfit =
          await ProductService
              .getTotalStockProfit();

      final currencySettings =
          await CurrencySettingsService
              .getCurrencySettings();

      //////////////////////////////////////////////////
      // EXPIRED COUNT
      //////////////////////////////////////////////////

      int expired = 0;

      for (final product
          in loadedProducts) {
        if (isExpired(
          product.expiryDate,
        )) {
          expired++;
        }
      }

      if (!mounted) {
        return;
      }

      setState(() {
        products = loadedProducts;

        lowStockCount =
            lowStockProducts.length;

        stockValue =
            totalStockValue;

        totalProfit =
            totalStockProfit;

        expiredCount = expired;

        currencySymbol =
            currencySettings[
                    'currencySymbol'] ??
                'TSh';

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Load products error: $e',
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
  // SEARCH PRODUCTS
  //////////////////////////////////////////////////

  Future<void> searchProducts(
    String query,
  ) async {
    if (query.trim().isEmpty) {
      loadProducts();

      return;
    }

    final results =
        await ProductService
            .searchProducts(
      query,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      products = results;
    });
  }

  //////////////////////////////////////////////////
  // DELETE PRODUCT
  //////////////////////////////////////////////////

  Future<void> deleteProduct(
    ProductModel product,
  ) async {
    final confirm =
        await showDialog<bool>(
      context: context,

      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Delete Product',
          ),

          content: Text(
            'Delete ${product.name}?',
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

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.red,
              ),

              child:
                  const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    await ProductService
        .deleteProduct(
      product.id,
    );

    loadProducts();
  }

  //////////////////////////////////////////////////
  // EDIT PRODUCT
  //////////////////////////////////////////////////

  Future<void> editProduct(
    ProductModel product,
  ) async {
    await Navigator.push(
      context,

      MaterialPageRoute(
        builder:
            (_) =>
                EditProductScreen(
          product: product,
        ),
      ),
    );

    loadProducts();
  }

  //////////////////////////////////////////////////
  // SEARCH BAR
  //////////////////////////////////////////////////

  Widget buildSearchBar() {
    return Container(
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
              0.04,
            ),

            blurRadius: 6,

            offset:
                const Offset(
              0,
              4,
            ),
          ),
        ],
      ),

      child: TextField(
        controller:
            searchController,

        onChanged:
            searchProducts,

        decoration:
            InputDecoration(
          hintText:
              'Search products...',

          prefixIcon: const Icon(
            Icons.search,
          ),

          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              24,
            ),

            borderSide:
                BorderSide.none,
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // STAT CARD
  //////////////////////////////////////////////////

  Widget buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
              0.04,
            ),

            blurRadius: 6,

            offset:
                const Offset(
              0,
              4,
            ),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        mainAxisAlignment:
            MainAxisAlignment
                .center,

        children: [
          Icon(
            icon,

            size: 30,

            color: color,
          ),

          const SizedBox(
            height: 10,
          ),

          Flexible(
            child: FittedBox(
              fit:
                  BoxFit.scaleDown,

              alignment:
                  Alignment.centerLeft,

              child: Text(
                value,

                style:
                    const TextStyle(
                  fontSize: 18,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(
            title,

            overflow:
                TextOverflow
                    .ellipsis,

            style: TextStyle(
              color:
                  Colors.grey
                      .shade700,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // QUICK ACTION CARD
  //////////////////////////////////////////////////

  Widget buildQuickActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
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
                0.04,
              ),

              blurRadius: 6,

              offset:
                  const Offset(
                0,
                4,
              ),
            ),
          ],
        ),

        child: Padding(
          padding:
              const EdgeInsets.all(
            16,
          ),

          child: Column(
            mainAxisAlignment:
                MainAxisAlignment
                    .center,

            children: [
              Container(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                decoration:
                    BoxDecoration(
                  color:
                      AppColors.primary
                          .withValues(alpha:
                    0.08,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),

                child: Icon(
                  icon,

                  size: 34,

                  color:
                      AppColors.primary,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              Flexible(
                child: Text(
                  title,

                  textAlign:
                      TextAlign.center,

                  maxLines: 2,

                  overflow:
                      TextOverflow
                          .ellipsis,

                  style:
                      const TextStyle(
                    fontSize: 16,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // PRODUCT CARD
  //////////////////////////////////////////////////

  Widget buildProductCard(
    ProductModel product,
  ) {
    final bool lowStock =
        product.isLowStock;

    final bool expired =
        product.isExpired;

    final double profit =
        ProductService
            .calculateProductProfit(
      product,
    );

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          28,
        ),

        border:
            expired
                ? Border.all(
                    color: Colors.red,
                    width: 2,
                  )
                : null,

        boxShadow: [
          BoxShadow(
            color:
                Colors.black
                    .withValues(alpha:
              0.04,
            ),

            blurRadius: 12,

            offset:
                const Offset(
              0,
              5,
            ),
          ),
        ],
      ),

      child: Padding(
        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,

          children: [
            //////////////////////////////////////////////////
            // IMAGE
            //////////////////////////////////////////////////

            ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                20,
              ),

              child: Container(
                width: 100,
                height: 100,

                color:
                    AppColors.primary
                        .withValues(alpha:
                  0.08,
                ),

                child:
                    product.imagePath
                                .isNotEmpty &&
                            File(
                              product
                                  .imagePath,
                            ).existsSync()
                        ? Image.file(
                            File(
                              product
                                  .imagePath,
                            ),

                            fit: BoxFit.cover,
                          )
                        : const Icon(
                            Icons.inventory_2,

                            size: 45,

                            color:
                                AppColors
                                    .primary,
                          ),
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

                children: [
                  //////////////////////////////////////////////////
                  // NAME
                  //////////////////////////////////////////////////

                  Text(
                    product.name,

                    maxLines: 2,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        const TextStyle(
                      fontSize: 18,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  //////////////////////////////////////////////////
                  // CATEGORY
                  //////////////////////////////////////////////////

                  Row(
                    children: [
                      const Icon(
                        Icons.category,

                        size: 16,

                        color:
                            Colors.blue,
                      ),

                      const SizedBox(
                        width: 5,
                      ),

                      Expanded(
                        child: Text(
                          product.category,

                          overflow:
                              TextOverflow
                                  .ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  //////////////////////////////////////////////////
                  // SUPPLIER
                  //////////////////////////////////////////////////

                  Row(
                    children: [
                      const Icon(
                        Icons.local_shipping,

                        size: 16,

                        color:
                            Colors.orange,
                      ),

                      const SizedBox(
                        width: 5,
                      ),

                      Expanded(
                        child: Text(
                          product.supplier,

                          overflow:
                              TextOverflow
                                  .ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  //////////////////////////////////////////////////
                  // EXPIRY
                  //////////////////////////////////////////////////

                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,

                        size: 16,

                        color:
                            Colors.red,
                      ),

                      const SizedBox(
                        width: 5,
                      ),

                      Expanded(
                        child: Text(
                          'Expiry: ${formatDate(product.expiryDate)}',

                          overflow:
                              TextOverflow
                                  .ellipsis,

                          style:
                              TextStyle(
                            color:
                                expired
                                    ? Colors
                                        .red
                                    : Colors
                                        .grey
                                        .shade700,

                            fontWeight:
                                expired
                                    ? FontWeight
                                        .bold
                                    : FontWeight
                                        .normal,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  //////////////////////////////////////////////////
                  // PRICE
                  //////////////////////////////////////////////////

                  Text(
                    formatMoney(
                      product
                          .sellingPrice,
                    ),

                    style:
                        const TextStyle(
                      fontSize: 16,

                      fontWeight:
                          FontWeight.bold,

                      color:
                          AppColors.primary,
                    ),
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  //////////////////////////////////////////////////
                  // PROFIT
                  //////////////////////////////////////////////////

                  Text(
                    'Profit: ${formatMoney(profit)}',

                    style:
                        const TextStyle(
                      color:
                          Colors.green,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  //////////////////////////////////////////////////
                  // STOCK
                  //////////////////////////////////////////////////

                  Row(
                    children: [
                      const Icon(
                        Icons.inventory,

                        size: 18,

                        color:
                            Colors.orange,
                      ),

                      const SizedBox(
                        width: 5,
                      ),

                      Text(
                        'Items: ${product.stock}',

                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,

                          color:
                              Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  //////////////////////////////////////////////////
                  // STATUS
                  //////////////////////////////////////////////////

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,

                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),

                        decoration:
                            BoxDecoration(
                          color:
                              lowStock
                                  ? Colors
                                      .orange
                                      .withValues(alpha:
                                      0.12,
                                    )
                                  : Colors
                                      .green
                                      .withValues(alpha:
                                      0.12,
                                    ),

                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),

                        child: Text(
                          lowStock
                              ? 'LOW STOCK'
                              : 'IN STOCK',

                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,

                            color:
                                lowStock
                                    ? Colors
                                        .orange
                                    : Colors
                                        .green,
                          ),
                        ),
                      ),

                      if (expired)
                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),

                          decoration:
                              BoxDecoration(
                            color: Colors.red
                                .withValues(alpha:
                              0.12,
                            ),

                            borderRadius:
                                BorderRadius.circular(
                              12,
                            ),
                          ),

                          child: const Text(
                            'EXPIRED',

                            style:
                                TextStyle(
                              color:
                                  Colors.red,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            //////////////////////////////////////////////////
            // MENU
            //////////////////////////////////////////////////

            PopupMenuButton<String>(
              onSelected: (value) {
                if (value ==
                    'edit') {
                  editProduct(
                    product,
                  );
                }

                if (value ==
                    'delete') {
                  deleteProduct(
                    product,
                  );
                }
              },

              itemBuilder: (_) {
                return [
                  const PopupMenuItem(
                    value: 'edit',

                    child: Text(
                      'Edit',
                    ),
                  ),

                  const PopupMenuItem(
                    value: 'delete',

                    child: Text(
                      'Delete',
                    ),
                  ),
                ];
              },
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
          'Products',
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
                      RefreshIndicator(
                    onRefresh:
                        loadProducts,

                    child: ListView(
                      padding:
                          const EdgeInsets.all(
                        18,
                      ),

                      children: [
                        buildSearchBar(),

                        const SizedBox(
                          height: 18,
                        ),

                        //////////////////////////////////////////////////
                        // STATS
                        //////////////////////////////////////////////////

                        GridView.count(
                          shrinkWrap:
                              true,

                          physics:
                              const NeverScrollableScrollPhysics(),

                          crossAxisCount:
                              2,

                          crossAxisSpacing:
                              14,

                          mainAxisSpacing:
                              14,

                          mainAxisExtent:
                              145,

                          children: [
                            buildStatCard(
                              title:
                                  'Products',

                              value:
                                  products
                                      .length
                                      .toString(),

                              icon:
                                  Icons
                                      .inventory,

                              color:
                                  AppColors
                                      .primary,
                            ),

                            buildStatCard(
                              title:
                                  'Low Stock',

                              value:
                                  lowStockCount
                                      .toString(),

                              icon:
                                  Icons
                                      .warning,

                              color:
                                  Colors
                                      .orange,
                            ),

                            buildStatCard(
                              title:
                                  'Stock Value',

                              value:
                                  formatMoney(
                                stockValue,
                              ),

                              icon:
                                  Icons
                                      .payments,

                              color:
                                  Colors
                                      .green,
                            ),

                            buildStatCard(
                              title:
                                  'Total Profit',

                              value:
                                  formatMoney(
                                totalProfit,
                              ),

                              icon:
                                  Icons
                                      .trending_up,

                              color:
                                  Colors
                                      .blue,
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        //////////////////////////////////////////////////
                        // EXPIRED ALERT
                        //////////////////////////////////////////////////

                        if (expiredCount >
                            0)
                          Container(
                            padding:
                                const EdgeInsets.all(
                              14,
                            ),

                            decoration:
                                BoxDecoration(
                              color: Colors.red
                                  .withValues(alpha:
                                0.12,
                              ),

                              borderRadius:
                                  BorderRadius.circular(
                                18,
                              ),
                            ),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning,

                                  color:
                                      Colors.red,
                                ),

                                const SizedBox(
                                  width: 10,
                                ),

                                Expanded(
                                  child: Text(
                                    '$expiredCount expired product(s) detected',

                                    style:
                                        const TextStyle(
                                      color:
                                          Colors.red,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(
                          height: 18,
                        ),

                        //////////////////////////////////////////////////
                        // QUICK ACTIONS
                        //////////////////////////////////////////////////

                        GridView.count(
                          shrinkWrap:
                              true,

                          physics:
                              const NeverScrollableScrollPhysics(),

                          crossAxisCount:
                              2,

                          crossAxisSpacing:
                              14,

                          mainAxisSpacing:
                              14,

                          mainAxisExtent:
                              150,

                          children: [
                            buildQuickActionCard(
                              icon:
                                  Icons.add_box,

                              title:
                                  'Add Product',

                              onTap:
                                  () async {
                                await Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder:
                                        (_) =>
                                            const AddProductScreen(),
                                  ),
                                );

                                loadProducts();
                              },
                            ),

                            buildQuickActionCard(
                              icon:
                                  Icons.category,

                              title:
                                  'Categories',

                              onTap:
                                  () async {
                                await Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder:
                                        (_) =>
                                            const CategoriesScreen(),
                                  ),
                                );

                                loadProducts();
                              },
                            ),

                            buildQuickActionCard(
                              icon: Icons
                                  .local_shipping,

                              title:
                                  'Suppliers',

                              onTap:
                                  () async {
                                await Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder:
                                        (_) =>
                                            const SuppliersScreen(),
                                  ),
                                );

                                loadProducts();
                              },
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        //////////////////////////////////////////////////
                        // PRODUCTS
                        //////////////////////////////////////////////////

                        if (products
                            .isEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(
                              vertical:
                                  60,
                            ),

                            child: Column(
                              children: [
                                Icon(
                                  Icons
                                      .inventory_2,

                                  size:
                                      90,

                                  color: Colors
                                      .grey
                                      .shade400,
                                ),

                                const SizedBox(
                                  height:
                                      18,
                                ),

                                Text(
                                  'No products found',

                                  style:
                                      TextStyle(
                                    fontSize:
                                        20,

                                    color: Colors
                                        .grey
                                        .shade600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap:
                                true,

                            physics:
                                const NeverScrollableScrollPhysics(),

                            itemCount:
                                products
                                    .length,

                            itemBuilder:
                                (
                              context,
                              index,
                            ) {
                              return buildProductCard(
                                products[
                                    index],
                              );
                            },
                          ),

                        const SizedBox(
                          height: 30,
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
    searchController.dispose();

    super.dispose();
  }
}