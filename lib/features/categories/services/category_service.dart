import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/category_model.dart';

class CategoryService {
  //////////////////////////////////////////////////
  // BOX
  //////////////////////////////////////////////////

  static const String boxName =
      'categories_box';

  //////////////////////////////////////////////////
  // OPEN BOX
  //////////////////////////////////////////////////

  static Future<Box<Map>> openBox() async {
    return await Hive.openBox<Map>(
      boxName,
    );
  }

  //////////////////////////////////////////////////
  // ADD CATEGORY
  //////////////////////////////////////////////////

  static Future<void>
      addCategory({
    required String name,
    required String description,
  }) async {
    final box = await openBox();

    final category =
        CategoryModel(
      id: const Uuid().v4(),

      name: name,

      description: description,
    );

    await box.put(
      category.id,
      category.toMap(),
    );
  }

  //////////////////////////////////////////////////
  // GET CATEGORIES
  //////////////////////////////////////////////////

  static Future<
      List<CategoryModel>>
      getCategories() async {
    final box = await openBox();

    final List<CategoryModel>
        categories = [];

    for (var item in box.values) {
      categories.add(
        CategoryModel.fromMap(item),
      );
    }

    return categories;
  }

  //////////////////////////////////////////////////
  // DELETE CATEGORY
  //////////////////////////////////////////////////

  static Future<void>
      deleteCategory(
    String id,
  ) async {
    final box = await openBox();

    await box.delete(id);
  }
}