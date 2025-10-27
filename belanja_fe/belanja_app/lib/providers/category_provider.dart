// providers/category_provider.dart
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/category_service.dart';

class CategoryProvider with ChangeNotifier {
  final CategoryService _categoryService = CategoryService();
  
  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isUnauthorized = false;

  // Getters
  List<Category> get categories => _categories;
  Category? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isUnauthorized => _isUnauthorized;

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error message
  void _setError(String? error) {
    _errorMessage = error;
    _isUnauthorized = error?.contains('Unauthorized') ?? false;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    _isUnauthorized = false;
    notifyListeners();
  }

  // Handle unauthorized error
  void _handleUnauthorizedError() {
    _isUnauthorized = true;
    _setError('Session expired. Please login again.');
  }

  // Fetch all categories
  Future<void> fetchCategories() async {
    _setLoading(true);
    _setError(null);
    
    try {
      _categories = await _categoryService.getAllCategories();
    } catch (e) {
      if (e.toString().contains('Unauthorized')) {
        _handleUnauthorizedError();
      } else {
        _setError(e.toString());
      }
    } finally {
      _setLoading(false);
    }
  }

  // Fetch category by ID
  Future<void> fetchCategoryById(int categoryId) async {
    _setLoading(true);
    _setError(null);
    
    try {
      _selectedCategory = await _categoryService.getCategoryById(categoryId);
    } catch (e) {
      if (e.toString().contains('Unauthorized')) {
        _handleUnauthorizedError();
      } else {
        _setError(e.toString());
      }
    } finally {
      _setLoading(false);
    }
  }

  // Create new category
  Future<bool> createCategory(CategoryRequest categoryRequest) async {
    _setLoading(true);
    _setError(null);
    
    try {
      final newCategory = await _categoryService.createCategory(categoryRequest);
      _categories.add(newCategory);
      notifyListeners();
      return true;
    } catch (e) {
      if (e.toString().contains('Unauthorized')) {
        _handleUnauthorizedError();
      } else {
        _setError(e.toString());
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update category
  Future<bool> updateCategory(int categoryId, CategoryRequest categoryRequest) async {
    _setLoading(true);
    _setError(null);
    
    try {
      final updatedCategory = await _categoryService.updateCategory(categoryId, categoryRequest);
      
      // Update in list
      final index = _categories.indexWhere((cat) => cat.id == categoryId);
      if (index != -1) {
        _categories[index] = updatedCategory;
      }
      
      // Update selected category if it's the same
      if (_selectedCategory?.id == categoryId) {
        _selectedCategory = updatedCategory;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      if (e.toString().contains('Unauthorized')) {
        _handleUnauthorizedError();
      } else {
        _setError(e.toString());
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete category
  Future<bool> deleteCategory(int categoryId) async {
    _setLoading(true);
    _setError(null);
    
    try {
      final success = await _categoryService.deleteCategory(categoryId);
      
      if (success) {
        _categories.removeWhere((cat) => cat.id == categoryId);
        
        // Clear selected category if it was deleted
        if (_selectedCategory?.id == categoryId) {
          _selectedCategory = null;
        }
        
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      if (e.toString().contains('Unauthorized')) {
        _handleUnauthorizedError();
      } else {
        _setError(e.toString());
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Clear selected category
  void clearSelectedCategory() {
    _selectedCategory = null;
    notifyListeners();
  }

  // Reset unauthorized state
  void resetUnauthorizedState() {
    _isUnauthorized = false;
    _errorMessage = null;
    notifyListeners();
  }
}