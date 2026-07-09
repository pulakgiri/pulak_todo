import 'dart:math' as math;
import 'package:get/get.dart';
import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/shared/models/category_model.dart';

class CategoryController extends GetxController {
  final categories = <CategoryModel>[].obs;
  final isLoading = false.obs;

  String _generateId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${math.Random().nextInt(99999)}';

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  void loadCategories() {
    final all = DatabaseService.categoryBox.values.toList();
    all.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    categories.assignAll(all);
  }

  Future<void> addCategory(CategoryModel c) async {
    c.id = _generateId();
    await DatabaseService.categoryBox.put(c.id, c);
    loadCategories();
  }

  Future<void> updateCategory(CategoryModel c) async {
    await DatabaseService.categoryBox.put(c.id, c);
    loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    final cat = DatabaseService.categoryBox.get(id);
    if (cat == null) return;
    if (cat.isDefault) {
      Get.snackbar('Cannot Delete', 'Default categories cannot be deleted.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    await DatabaseService.categoryBox.delete(id);
    loadCategories();
  }

  CategoryModel? getCategoryById(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  String getCategoryName(String id) => getCategoryById(id)?.name ?? 'Personal';
}
