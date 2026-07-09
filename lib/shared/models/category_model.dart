import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 3)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int colorValue;

  @HiveField(3)
  String icon;

  @HiveField(4)
  bool isDefault;

  @HiveField(5)
  DateTime createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.icon = 'label',
    this.isDefault = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  static List<CategoryModel> defaults() => [
        CategoryModel(
          id: 'personal',
          name: 'Personal',
          colorValue: 0xFF6C63FF,
          icon: 'person',
          isDefault: true,
        ),
        CategoryModel(
          id: 'work',
          name: 'Work',
          colorValue: 0xFF2196F3,
          icon: 'work',
          isDefault: true,
        ),
        CategoryModel(
          id: 'shopping',
          name: 'Shopping',
          colorValue: 0xFF4CAF50,
          icon: 'shopping_cart',
          isDefault: true,
        ),
        CategoryModel(
          id: 'health',
          name: 'Health',
          colorValue: 0xFFFF6584,
          icon: 'favorite',
          isDefault: true,
        ),
        CategoryModel(
          id: 'education',
          name: 'Education',
          colorValue: 0xFFFF9800,
          icon: 'school',
          isDefault: true,
        ),
        CategoryModel(
          id: 'finance',
          name: 'Finance',
          colorValue: 0xFF00BCD4,
          icon: 'attach_money',
          isDefault: true,
        ),
      ];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'icon': icon,
        'isDefault': isDefault,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        name: json['name'] as String,
        colorValue: json['colorValue'] as int,
        icon: json['icon'] as String? ?? 'label',
        isDefault: json['isDefault'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );
}
