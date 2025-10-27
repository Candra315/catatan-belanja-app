// screens/shopping_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../models/shopping_item.dart';
import 'add_edit_item_screen.dart';

class ShoppingScreen extends StatefulWidget {
  final int shoppingId;
  
  const ShoppingScreen({
    Key? key,
    required this.shoppingId,
  }) : super(key: key);

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ShoppingProvider>(context, listen: false)
          .loadShoppingItems(widget.shoppingId);
    });
  }

  // Method untuk menghitung total belanja
  double _calculateTotal(List<ShoppingItem> purchasedItems) {
    return purchasedItems
        .where((item) => item.actualPrice != null)
        .fold(0.0, (sum, item) => sum + item.actualPrice!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ShoppingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${provider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.clearError();
                      provider.loadShoppingItems(widget.shoppingId);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final unpurchasedItems = provider.unpurchasedItems;
          final purchasedItems = provider.purchasedItems;
          final totalSpent = _calculateTotal(purchasedItems);

          return RefreshIndicator(
            onRefresh: () => provider.loadShoppingItems(widget.shoppingId),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Total Belanja Card
                if (purchasedItems.isNotEmpty)
                  Card(
                    color: Colors.green.shade50,
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Belanja',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${purchasedItems.length} item${purchasedItems.length > 1 ? 's' : ''}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Rp ${totalSpent.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Unpurchased Items Section
                if (unpurchasedItems.isNotEmpty) ...[
                  Row(
                    children: [
                      const Text(
                        'To Buy',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${unpurchasedItems.length}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...unpurchasedItems.map((item) => _buildItemCard(item, provider)),
                  const SizedBox(height: 24),
                ],

                // Purchased Items Section
                if (purchasedItems.isNotEmpty) ...[
                  Row(
                    children: [
                      const Text(
                        'Purchased',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${purchasedItems.length}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...purchasedItems.map((item) => _buildItemCard(item, provider)),
                ],

                // Empty State
                if (provider.items.isEmpty)
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No items in your shopping list',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddItem(context),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildItemCard(ShoppingItem item, ShoppingProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: item.purchased,
          onChanged: (value) => _togglePurchase(item, provider),
        ),
        title: Text(
          item.name,
          style: TextStyle(
            decoration: item.purchased ? TextDecoration.lineThrough : null,
            color: item.purchased ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quantity: ${item.quantity}'),
            if (item.actualPrice != null)
              Text(
                'Price: Rp ${item.actualPrice!.toStringAsFixed(0)}',
                style: TextStyle(
                  color: item.purchased ? Colors.green.shade600 : Colors.black87,
                  fontWeight: item.purchased ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(value, item, provider),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Text('Edit'),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  void _togglePurchase(ShoppingItem item, ShoppingProvider provider) {
    if (!item.purchased) {
      _showPurchaseDialog(item, provider);
    }
  }

  void _showPurchaseDialog(ShoppingItem item, ShoppingProvider provider) {
    final priceController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Purchase ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Actual Price',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final price = double.tryParse(priceController.text) ?? 0;
              provider.togglePurchaseStatus(item.id, price);
              Navigator.pop(context);
            },
            child: const Text('Purchase'),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action, ShoppingItem item, ShoppingProvider provider) {
    switch (action) {
      case 'edit':
        _navigateToEditItem(context, item);
        break;
      case 'delete':
        _showDeleteDialog(item, provider);
        break;
    }
  }

  void _showDeleteDialog(ShoppingItem item, ShoppingProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteShoppingItem(widget.shoppingId, item.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _navigateToAddItem(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditItemScreen(
          shoppingId: widget.shoppingId,
        ),
      ),
    );
  }

  void _navigateToEditItem(BuildContext context, ShoppingItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditItemScreen(
          shoppingId: widget.shoppingId,
          item: item,
        ),
      ),
    );
  }
}