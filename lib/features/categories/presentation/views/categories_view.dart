import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_constants.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/features/categories/presentation/controllers/category_controller.dart';
import 'package:pulak_todo/features/tasks/presentation/controllers/task_controller.dart';
import 'package:pulak_todo/shared/models/category_model.dart';

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final ctrl = Get.find<CategoryController>();
    final taskCtrl = Get.find<TaskController>();

    return Obx(() => Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text('Categories', style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.bold)),
      ),
      body: ctrl.categories.isEmpty
          ? Center(child: Text('No categories', style: GoogleFonts.inter(color: tc.subtextColor)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ctrl.categories.length,
              itemBuilder: (_, i) {
                final cat = ctrl.categories[i];
                final taskCount = taskCtrl.tasks.where((t) => t.categoryId == cat.id).length;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: tc.cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(cat.colorValue).withAlpha(40),
                      child: Icon(Icons.label, color: Color(cat.colorValue)),
                    ),
                    title: Text(cat.name, style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.w600)),
                    subtitle: Text('$taskCount tasks', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
                    trailing: cat.isDefault
                        ? Icon(Icons.lock_outline, color: tc.subtextColor, size: 18)
                        : IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => ctrl.deleteCategory(cat.id),
                          ),
                  ),
                ).animate(delay: Duration(milliseconds: i * 50)).fadeIn().slideX(begin: 0.05);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context, tc, ctrl),
        backgroundColor: tc.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    ));
  }

  void _showAddSheet(BuildContext context, ThemeController tc, CategoryController ctrl) {
    final nameCtrl = TextEditingController();
    int selectedColor = AppConstants.paletteColors.first;
    String selectedIcon = AppConstants.categoryIconNames.first;

    showModalBottomSheet(
      context: context,
      backgroundColor: tc.cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Category', style: GoogleFonts.inter(color: tc.textColor, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                style: GoogleFonts.inter(color: tc.textColor),
                decoration: const InputDecoration(labelText: 'Category Name'),
              ),
              const SizedBox(height: 16),
              Text('Color', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AppConstants.paletteColors.take(12).map((cv) => GestureDetector(
                  onTap: () => setState(() => selectedColor = cv),
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: Color(cv),
                      shape: BoxShape.circle,
                      border: Border.all(color: selectedColor == cv ? Colors.white : Colors.transparent, width: 2),
                    ),
                    child: selectedColor == cv ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                  ),
                )).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    ctrl.addCategory(CategoryModel(
                      id: '',
                      name: nameCtrl.text.trim(),
                      colorValue: selectedColor,
                      icon: selectedIcon,
                    ));
                    Get.back();
                  },
                  child: Text('Add Category', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
