// models/shopping_item.dart - FIXED VERSION
class ShoppingItem {
  final int id;
  final int shoppingListId;
  final int? categoryId;
  final String name;
  final int quantity;
  final double? price;
  final double? actualPrice;
  final bool purchased;
  final String? category;
  final DateTime createdAt;
  final DateTime updatedAt;

  ShoppingItem({
    required this.id,
    required this.shoppingListId,
    this.categoryId,
    required this.name,
    required this.quantity,
    this.price,
    this.actualPrice,
    required this.purchased,
    this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'],
      shoppingListId: json['shopping_list_id'],
      categoryId: json['category_id'],
      name: json['name'],
      quantity: json['quantity'],
      // FIX: Safe conversion to double with null check
      price: _safeToDouble(json['price']),
      actualPrice: _safeToDouble(json['actual_price']),
      purchased: json['purchased'] == 1 || json['purchased'] == true || json['purchased'] == '1',
      category: json['category'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Helper method for safe double conversion - IMPROVED VERSION
  static double? _safeToDouble(dynamic value) {
    if (value == null) return null;
    
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Handle empty strings
      if (value.isEmpty) return null;
      
      // Remove any currency symbols, commas, and extra whitespace
      String cleanValue = value
          .replaceAll(RegExp(r'[^\d.-]'), '') // Remove non-numeric characters except . and -
          .trim();
      
      // Handle empty string after cleaning
      if (cleanValue.isEmpty) return null;
      
      // Try to parse the cleaned value
      final parsed = double.tryParse(cleanValue);
      return parsed;
    }
    
    // Handle other numeric types that might be returned
    try {
      return double.parse(value.toString());
    } catch (e) {
      print('Warning: Could not parse value to double: $value (${value.runtimeType})');
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopping_list_id': shoppingListId,
      'category_id': categoryId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'actual_price': actualPrice,
      'purchased': purchased,
      'category': category,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ShoppingItem copyWith({
    int? id,
    int? shoppingListId,
    int? categoryId,
    String? name,
    int? quantity,
    double? price,
    double? actualPrice,
    bool? purchased,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      shoppingListId: shoppingListId ?? this.shoppingListId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      actualPrice: actualPrice ?? this.actualPrice,
      purchased: purchased ?? this.purchased,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Request models
class CreateShoppingItemRequest {
  final String name;
  final int quantity;
  final String unit;
  final double estimatedPrice;
  final String notes;
  final String priority;

  CreateShoppingItemRequest({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.estimatedPrice,
    required this.notes,
    required this.priority,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'estimated_price': estimatedPrice,
      'notes': notes,
      'priority': priority,
    };
  }
}

class UpdateShoppingItemRequest {
  final String name;
  final int quantity;
  final String unit;
  final double estimatedPrice;
  final String notes;
  final String priority;

  UpdateShoppingItemRequest({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.estimatedPrice,
    required this.notes,
    required this.priority,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'estimated_price': estimatedPrice,
      'notes': notes,
      'priority': priority,
    };
  }
}

class PurchaseItemRequest {
  final double actualPrice;
  final DateTime purchasedAt;

  PurchaseItemRequest({
    required this.actualPrice,
    required this.purchasedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'actual_price': actualPrice,
      'purchased_at': purchasedAt.toIso8601String(),
    };
  }
}