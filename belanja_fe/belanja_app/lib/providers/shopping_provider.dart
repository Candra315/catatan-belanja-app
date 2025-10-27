// providers/shopping_provider.dart
import 'package:flutter/foundation.dart';
import '../models/shopping_item.dart';
import '../services/shopping_service.dart';

class ShoppingProvider with ChangeNotifier {
  final ShoppingService _shoppingService = ShoppingService();
  
  List<ShoppingItem> _items = [];
  bool _isLoading = false;
  String _error = '';
  bool _isUnauthorized = false;
  
  List<ShoppingItem> get items => _items;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get isUnauthorized => _isUnauthorized;
  
  // Get purchased items
  List<ShoppingItem> get purchasedItems => 
      _items.where((item) => item.purchased).toList();
  
  // Get unpurchased items
  List<ShoppingItem> get unpurchasedItems => 
      _items.where((item) => !item.purchased).toList();
  
  // Clear error
  void clearError() {
    _error = '';
    _isUnauthorized = false;
    notifyListeners();
  }
  
  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  // Set error state
  void _setError(String error) {
    _error = error;
    _isLoading = false;
    
    // Check if error is unauthorized
    if (error.contains('Unauthorized') || error.contains('401')) {
      _isUnauthorized = true;
    }
    
    notifyListeners();
  }
  
  // Handle authentication errors
  void _handleAuthError(String error) {
    if (error.contains('Unauthorized') || error.contains('401')) {
      _isUnauthorized = true;
      _error = 'Session expired. Please login again.';
    } else {
      _error = error;
    }
    _isLoading = false;
    notifyListeners();
  }
  
  // Load shopping items
  Future<void> loadShoppingItems(int shoppingId) async {
    _setLoading(true);
    clearError();
    
    try {
      _items = await _shoppingService.getShoppingItems(shoppingId);
      _setLoading(false);
    } catch (e) {
      _handleAuthError(e.toString());
    }
  }
  
  // Get shopping item by ID
  Future<ShoppingItem?> getShoppingItemById(int shoppingId, int itemId) async {
    try {
      return await _shoppingService.getShoppingItemById(shoppingId, itemId);
    } catch (e) {
      _handleAuthError(e.toString());
      return null;
    }
  }
  
  // Create shopping item
  Future<bool> createShoppingItem(
    int shoppingId,
    CreateShoppingItemRequest request,
  ) async {
    _setLoading(true);
    clearError();
    
    try {
      final newItem = await _shoppingService.createShoppingItem(shoppingId, request);
      _items.add(newItem);
      _setLoading(false);
      return true;
    } catch (e) {
      _handleAuthError(e.toString());
      return false;
    }
  }
  
  // Update shopping item
  Future<bool> updateShoppingItem(
    int shoppingId,
    int itemId,
    UpdateShoppingItemRequest request,
  ) async {
    _setLoading(true);
    clearError();
    
    try {
      final updatedItem = await _shoppingService.updateShoppingItem(
        shoppingId,
        itemId,
        request,
      );
      
      final index = _items.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        _items[index] = updatedItem;
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _handleAuthError(e.toString());
      return false;
    }
  }
  
  // Purchase item
  Future<bool> purchaseItem(int itemId, PurchaseItemRequest request) async {
    _setLoading(true);
    clearError();
    
    try {
      final purchasedItem = await _shoppingService.purchaseItem(itemId, request);
      
      final index = _items.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        _items[index] = purchasedItem;
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _handleAuthError(e.toString());
      return false;
    }
  }
  
  // Delete shopping item
  Future<bool> deleteShoppingItem(int shoppingId, int itemId) async {
    _setLoading(true);
    clearError();
    
    try {
      final success = await _shoppingService.deleteShoppingItem(shoppingId, itemId);
      
      if (success) {
        _items.removeWhere((item) => item.id == itemId);
      }
      
      _setLoading(false);
      return success;
    } catch (e) {
      _handleAuthError(e.toString());
      return false;
    }
  }
  
  // Toggle purchase status (helper method)
  Future<bool> togglePurchaseStatus(int itemId, double actualPrice) async {
    final item = _items.firstWhere((item) => item.id == itemId);
    
    if (item.purchased) {
      // If already purchased, you might want to implement unpurchase logic
      // This depends on your API capabilities
      return false;
    } else {
      // Purchase the item
      final request = PurchaseItemRequest(
        actualPrice: actualPrice,
        purchasedAt: DateTime.now(),
      );
      return await purchaseItem(itemId, request);
    }
  }
  
  // Reset unauthorized state (call this after successful login)
  void resetAuthState() {
    _isUnauthorized = false;
    _error = '';
    notifyListeners();
  }
}