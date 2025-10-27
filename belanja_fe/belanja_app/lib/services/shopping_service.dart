// services/shopping_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shopping_item.dart';

class ShoppingService {
  static const String baseUrl =
      'http://192.168.0.106:8000/api'; // Ganti dengan base URL Anda

  // Get token from SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Get headers with authorization token
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET Shopping list items
  Future<List<ShoppingItem>> getShoppingItems(int shoppingId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/shopping-lists/$shoppingId/items'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> itemsData = data['data'];

        return itemsData.map((item) => ShoppingItem.fromJson(item)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception(
          'Failed to load shopping items: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching shopping items: $e');
    }
  }

  // GET Shopping list item by ID
  Future<ShoppingItem> getShoppingItemById(int shoppingId, int itemId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/shopping-lists/$shoppingId/items/$itemId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return ShoppingItem.fromJson(data['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception('Failed to load shopping item: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching shopping item: $e');
    }
  }

  // POST Create Shopping List Item
  Future<ShoppingItem> createShoppingItem(
    int shoppingId,
    CreateShoppingItemRequest request,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/shopping-lists/$shoppingId/items'),
        headers: headers,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        return ShoppingItem.fromJson(data['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception(
          'Failed to create shopping item: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error creating shopping item: $e');
    }
  }

  // PUT Update Shopping List Item
  Future<ShoppingItem> updateShoppingItem(
    int shoppingId,
    int itemId,
    UpdateShoppingItemRequest request,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/shopping-lists/$shoppingId/items/$itemId'),
        headers: headers,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return ShoppingItem.fromJson(data['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception(
          'Failed to update shopping item: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error updating shopping item: $e');
    }
  }

  // PUT Purchase Shopping List Item
  Future<ShoppingItem> purchaseItem(
    int itemId,
    PurchaseItemRequest request,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/shopping-list-items/$itemId/purchase'),
        headers: headers,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return ShoppingItem.fromJson(data['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception('Failed to purchase item: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error purchasing item: $e');
    }
  }

  // DELETE Shopping List Item
  Future<bool> deleteShoppingItem(int shoppingId, int itemId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/shopping-lists/$shoppingId/items/$itemId'),
        headers: headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception(
          'Failed to delete shopping item: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error deleting shopping item: $e');
    }
  }
}
