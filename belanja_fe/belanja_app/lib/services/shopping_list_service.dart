// services/shopping_list_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/shopping_list.dart';
import 'auth_service.dart';

class ShoppingListService {
  static const String baseUrl = 'http://192.168.0.106:8000/api';
  final AuthService _authService = AuthService();

  // Headers untuk request dengan token
  Future<Map<String, String>> get headers async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET All Shopping Lists
  Future<List<ShoppingList>> getAllShoppingLists() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/shopping-lists'),
        headers: await headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final List<dynamic> data = jsonResponse['data'];

        return data.map((json) => ShoppingList.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception(
          'Failed to load shopping lists: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching shopping lists: $e');
    }
  }

  // GET Shopping List by ID
  Future<ShoppingList> getShoppingListById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/shopping-lists/$id'),
        headers: await headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final Map<String, dynamic> data = jsonResponse['data'];

        return ShoppingList.fromJson(data);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception('Failed to load shopping list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching shopping list: $e');
    }
  }

  // POST Create Shopping List
  Future<ShoppingList> createShoppingList(
    CreateShoppingListRequest request,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/shopping-lists'),
        headers: await headers,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final Map<String, dynamic> data = jsonResponse['data'];

        return ShoppingList.fromJson(data);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to create shopping list');
      }
    } catch (e) {
      throw Exception('Error creating shopping list: $e');
    }
  }

  // PUT Update Shopping List
  Future<ShoppingList> updateShoppingList(
    int id,
    UpdateShoppingListRequest request,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/shopping-lists/$id'),
        headers: await headers,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final Map<String, dynamic> data = jsonResponse['data'];

        return ShoppingList.fromJson(data);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to update shopping list');
      }
    } catch (e) {
      throw Exception('Error updating shopping list: $e');
    }
  }

  // PUT Complete Shopping List
  Future<ShoppingList> completeShoppingList(int id) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/shopping-lists/$id/complete'),
        headers: await headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final Map<String, dynamic> data = jsonResponse['data'];

        return ShoppingList.fromJson(data);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to complete shopping list');
      }
    } catch (e) {
      throw Exception('Error completing shopping list: $e');
    }
  }

  // DELETE Shopping List
  Future<bool> deleteShoppingList(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/shopping-lists/$id'),
        headers: await headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to delete shopping list');
      }
    } catch (e) {
      throw Exception('Error deleting shopping list: $e');
    }
  }
}
