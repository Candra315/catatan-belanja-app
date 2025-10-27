// services/category_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category.dart';

class CategoryService {
  static const String baseUrl =
      'http://192.168.0.106:8000/api'; // Ganti dengan base URL Anda

  // Get auth token from SharedPreferences
  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Headers dengan auth token
  Future<Map<String, String>> get headers async {
    final token = await _getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET All Categories
  Future<List<Category>> getAllCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: await headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> categoriesData = jsonData['data'];

        return categoriesData.map((json) => Category.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  // GET Category by ID
  Future<Category> getCategoryById(int categoryId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories/$categoryId'),
        headers: await headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Category.fromJson(jsonData['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        throw Exception('Failed to load category: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching category: $e');
    }
  }

  // POST Create Category
  Future<Category> createCategory(CategoryRequest categoryRequest) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/categories'),
        headers: await headers,
        body: json.encode(categoryRequest.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Category.fromJson(jsonData['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        final error = json.decode(response.body);
        throw Exception(
          error['message'] ??
              'Failed to create category: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error creating category: $e');
    }
  }

  // PUT Update Category
  Future<Category> updateCategory(
    int categoryId,
    CategoryRequest categoryRequest,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/categories/$categoryId'),
        headers: await headers,
        body: json.encode(categoryRequest.toJson()),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Category.fromJson(jsonData['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        final error = json.decode(response.body);
        throw Exception(
          error['message'] ??
              'Failed to update category: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error updating category: $e');
    }
  }

  // DELETE Category
  Future<bool> deleteCategory(int categoryId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/categories/$categoryId'),
        headers: await headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else {
        final error = json.decode(response.body);
        throw Exception(
          error['message'] ??
              'Failed to delete category: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error deleting category: $e');
    }
  }
}
