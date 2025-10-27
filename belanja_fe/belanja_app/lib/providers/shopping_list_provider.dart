// providers/shopping_list_provider.dart
import 'package:flutter/material.dart';
import '../models/shopping_list.dart';
import '../services/shopping_list_service.dart';
import '../services/auth_service.dart';

class ShoppingListProvider with ChangeNotifier {
  final ShoppingListService _service = ShoppingListService();
  final AuthService _authService = AuthService();
  
  List<ShoppingList> _shoppingLists = [];
  ShoppingList? _selectedShoppingList;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<ShoppingList> get shoppingLists => _shoppingLists;
  ShoppingList? get selectedShoppingList => _selectedShoppingList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error message
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Check if user is authenticated before making requests
  Future<bool> _checkAuthentication() async {
    final isLoggedIn = await _authService.isLoggedIn();
    if (!isLoggedIn) {
      _setError('Please login to access shopping lists');
      return false;
    }
    return true;
  }

  // Handle unauthorized errors
  void _handleUnauthorizedError() {
    _setError('Session expired. Please login again');
    // You might want to navigate to login screen here
    // or emit an event to handle logout
  }

  // Fetch all shopping lists
  Future<void> fetchAllShoppingLists() async {
    if (!await _checkAuthentication()) return;
    
    _setLoading(true);
    _setError(null);
    
    try {
      _shoppingLists = await _service.getAllShoppingLists();
      notifyListeners();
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

  // Fetch shopping list by ID
  Future<void> fetchShoppingListById(int id) async {
    if (!await _checkAuthentication()) return;
    
    _setLoading(true);
    _setError(null);
    
    try {
      _selectedShoppingList = await _service.getShoppingListById(id);
      notifyListeners();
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

  // Create new shopping list
  Future<bool> createShoppingList(CreateShoppingListRequest request) async {
    if (!await _checkAuthentication()) return false;
    
    _setLoading(true);
    _setError(null);
    
    try {
      final newShoppingList = await _service.createShoppingList(request);
      _shoppingLists.add(newShoppingList);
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

  // Update shopping list
  Future<bool> updateShoppingList(int id, UpdateShoppingListRequest request) async {
    if (!await _checkAuthentication()) return false;
    
    _setLoading(true);
    _setError(null);
    
    try {
      final updatedShoppingList = await _service.updateShoppingList(id, request);
      
      // Update in the list
      final index = _shoppingLists.indexWhere((list) => list.id == id);
      if (index != -1) {
        _shoppingLists[index] = updatedShoppingList;
      }
      
      // Update selected if it's the same
      if (_selectedShoppingList?.id == id) {
        _selectedShoppingList = updatedShoppingList;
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

  // Complete shopping list
  Future<bool> completeShoppingList(int id) async {
    if (!await _checkAuthentication()) return false;
    
    _setLoading(true);
    _setError(null);
    
    try {
      final completedShoppingList = await _service.completeShoppingList(id);
      
      // Update in the list
      final index = _shoppingLists.indexWhere((list) => list.id == id);
      if (index != -1) {
        _shoppingLists[index] = completedShoppingList;
      }
      
      // Update selected if it's the same
      if (_selectedShoppingList?.id == id) {
        _selectedShoppingList = completedShoppingList;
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

  // Delete shopping list
  Future<bool> deleteShoppingList(int id) async {
    if (!await _checkAuthentication()) return false;
    
    _setLoading(true);
    _setError(null);
    
    try {
      final success = await _service.deleteShoppingList(id);
      
      if (success) {
        _shoppingLists.removeWhere((list) => list.id == id);
        
        // Clear selected if it's the same
        if (_selectedShoppingList?.id == id) {
          _selectedShoppingList = null;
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

  // Clear selected shopping list
  void clearSelectedShoppingList() {
    _selectedShoppingList = null;
    notifyListeners();
  }

  // Clear all data (useful when user logs out)
  void clearAllData() {
    _shoppingLists.clear();
    _selectedShoppingList = null;
    _errorMessage = null;
    notifyListeners();
  }
}