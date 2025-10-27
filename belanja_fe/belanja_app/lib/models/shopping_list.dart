// models/shopping_list_model.dart
class ShoppingList {
  final int id;
  final String name;
  final String description;
  final bool completed;
  final int userId;
  final List<dynamic> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  ShoppingList({
    required this.id,
    required this.name,
    required this.description,
    required this.completed,
    required this.userId,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShoppingList.fromJson(Map<String, dynamic> json) {
    return ShoppingList(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      completed: json['completed'] == 1 || json['completed'] == true,
      userId: json['user_id'],
      items: json['items'] ?? [],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'completed': completed,
      'user_id': userId,
      'items': items,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class CreateShoppingListRequest {
  final String name;
  final String description;
  final int categoryId;
  final String dueDate;

  CreateShoppingListRequest({
    required this.name,
    required this.description,
    required this.categoryId,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category_id': categoryId,
      'due_date': dueDate,
    };
  }
}

class UpdateShoppingListRequest {
  final String name;
  final String description;
  final int categoryId;
  final String dueDate;

  UpdateShoppingListRequest({
    required this.name,
    required this.description,
    required this.categoryId,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category_id': categoryId,
      'due_date': dueDate,
    };
  }
}