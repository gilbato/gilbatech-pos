import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../models/category_model.dart';

//////////////////////////////////////////////////
// SERVICE
//////////////////////////////////////////////////

import '../services/category_service.dart';

class CategoriesScreen
    extends StatefulWidget {
  const CategoriesScreen({
    super.key,
  });

  @override
  State<CategoriesScreen>
      createState() =>
          _CategoriesScreenState();
}

class _CategoriesScreenState
    extends State<CategoriesScreen> {
  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      nameController =
      TextEditingController();

  final TextEditingController
      descriptionController =
      TextEditingController();

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<CategoryModel> categories =
      [];

  bool isLoading = true;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadCategories();
  }

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void>
      loadCategories() async {
    try {
      final data =
          await CategoryService
              .getCategories();

      if (!mounted) {
        return;
      }

      setState(() {
        categories = data;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Load categories error: $e',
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
  // ADD CATEGORY
  //////////////////////////////////////////////////

  Future<void>
      addCategory() async {
    if (nameController.text
        .trim()
        .isEmpty) {
      showMessage(
        'Enter category name',
      );

      return;
    }

    try {
      await CategoryService
          .addCategory(
        name:
            nameController.text
                .trim(),

        description:
            descriptionController
                .text
                .trim(),
      );

      nameController.clear();

      descriptionController
          .clear();

      if (!mounted) {
        return;
      }

      Navigator.pop(context);

      showMessage(
        'Category added successfully',
      );

      loadCategories();
    } catch (e) {
      showMessage(
        e.toString(),
      );
    }
  }

  //////////////////////////////////////////////////
  // DELETE
  //////////////////////////////////////////////////

  Future<void>
      deleteCategory(
    CategoryModel category,
  ) async {
    try {
      await CategoryService
          .deleteCategory(
        category.id,
      );

      showMessage(
        'Category deleted',
      );

      loadCategories();
    } catch (e) {
      showMessage(
        e.toString(),
      );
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
        content: Text(
          message,
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // SHOW ADD DIALOG
  //////////////////////////////////////////////////

  void showAddDialog() {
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

            child: Column(
              mainAxisSize:
                  MainAxisSize.min,

              children: [
                //////////////////////////////////////////////////
                // TITLE
                //////////////////////////////////////////////////

                const Text(
                  'Add Category',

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

                TextField(
                  controller:
                      nameController,

                  decoration:
                      InputDecoration(
                    labelText:
                        'Category Name',

                    prefixIcon:
                        const Icon(
                      Icons.category,
                    ),

                    filled: true,

                    fillColor:
                        AppColors
                            .background,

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

                const SizedBox(
                  height: 18,
                ),

                //////////////////////////////////////////////////
                // DESCRIPTION
                //////////////////////////////////////////////////

                TextField(
                  controller:
                      descriptionController,

                  maxLines: 3,

                  decoration:
                      InputDecoration(
                    labelText:
                        'Description',

                    prefixIcon:
                        const Icon(
                      Icons.notes,
                    ),

                    filled: true,

                    fillColor:
                        AppColors
                            .background,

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

                const SizedBox(
                  height: 24,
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
                        addCategory,

                    icon: const Icon(
                      Icons.save,
                    ),

                    label: const Text(
                      'SAVE CATEGORY',

                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,

                        fontSize: 16,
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
                  height: 12,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  //////////////////////////////////////////////////
  // CATEGORY CARD
  //////////////////////////////////////////////////

  Widget buildCategoryCard(
    CategoryModel category,
  ) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),

      padding:
          const EdgeInsets.all(18),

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
        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 65,
            height: 65,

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
              Icons.category,

              color:
                  AppColors.primary,

              size: 34,
            ),
          ),

          const SizedBox(
            width: 16,
          ),

          //////////////////////////////////////////////////
          // TEXT
          //////////////////////////////////////////////////

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  category.name,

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

                Text(
                  category
                          .description
                          .isEmpty
                      ? 'No description'
                      : category
                          .description,

                  style:
                      TextStyle(
                    color:
                        Colors.grey
                            .shade700,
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
              deleteCategory(
                category,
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
          'Categories',
        ),

        centerTitle: true,
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed:
            showAddDialog,

        backgroundColor:
            AppColors.primary,

        icon: const Icon(
          Icons.add,
        ),

        label: const Text(
          'Add Category',
        ),
      ),

      body:
          isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
              : categories.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        children: [
                          Icon(
                            Icons.category,

                            size: 90,

                            color: Colors
                                .grey
                                .shade400,
                          ),

                          const SizedBox(
                            height: 18,
                          ),

                          Text(
                            'No Categories Yet',

                            style:
                                TextStyle(
                              fontSize: 18,

                              fontWeight:
                                  FontWeight
                                      .bold,

                              color: Colors
                                  .grey
                                  .shade700,
                            ),
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          Text(
                            'Create categories for your products',

                            style:
                                TextStyle(
                              color: Colors
                                  .grey
                                  .shade600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding:
                          const EdgeInsets.all(
                        20,
                      ),

                      itemCount:
                          categories.length,

                      itemBuilder:
                          (
                            context,
                            index,
                          ) {
                        final category =
                            categories[
                                index];

                        return buildCategoryCard(
                          category,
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

    descriptionController
        .dispose();

    super.dispose();
  }
}