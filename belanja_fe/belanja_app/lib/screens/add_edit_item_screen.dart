// screens/add_edit_item_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../models/shopping_item.dart';

class AddEditItemScreen extends StatefulWidget {
  final int shoppingId;
  final ShoppingItem? item; // null for add, non-null for edit

  const AddEditItemScreen({
    Key? key,
    required this.shoppingId,
    this.item,
  }) : super(key: key);

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _quantityController;
  late TextEditingController _unitController;
  late TextEditingController _estimatedPriceController;
  late TextEditingController _notesController;
  
  String _selectedPriority = 'medium';
  final List<String> _priorities = ['low', 'medium', 'high'];
  
  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    if (isEditing) {
      // Initialize with existing item data
      _nameController = TextEditingController(text: widget.item!.name);
      _quantityController = TextEditingController(text: widget.item!.quantity.toString());
      _unitController = TextEditingController(); // API doesn't return unit
      _estimatedPriceController = TextEditingController(); // API doesn't return estimated price
      _notesController = TextEditingController(); // API doesn't return notes
    } else {
      // Initialize empty for new item
      _nameController = TextEditingController();
      _quantityController = TextEditingController(text: '1');
      _unitController = TextEditingController();
      _estimatedPriceController = TextEditingController();
      _notesController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _estimatedPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Item' : 'Add Item'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ShoppingProvider>(
        builder: (context, provider, child) {
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Name Field
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Item Name *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter item name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Quantity Field
                      TextFormField(
                        controller: _quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity *',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter quantity';
                          }
                          if (int.tryParse(value) == null || int.parse(value) < 1) {
                            return 'Please enter valid quantity';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Unit Field
                      TextFormField(
                        controller: _unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          hintText: 'e.g., pieces, kg, liters',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Estimated Price Field
                      TextFormField(
                        controller: _estimatedPriceController,
                        decoration: const InputDecoration(
                          labelText: 'Estimated Price',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (double.tryParse(value) == null || double.parse(value) < 0) {
                              return 'Please enter valid price';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Priority Dropdown
                      DropdownButtonFormField<String>(
                        value: _selectedPriority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          border: OutlineInputBorder(),
                        ),
                        items: _priorities.map((priority) {
                          return DropdownMenuItem(
                            value: priority,
                            child: Text(priority.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedPriority = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Notes Field
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          hintText: 'Additional notes about this item',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 32),

                      // Save Button
                      ElevatedButton(
                        onPressed: provider.isLoading ? null : _saveItem,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          isEditing ? 'Update Item' : 'Add Item',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Cancel Button
                      TextButton(
                        onPressed: provider.isLoading ? null : () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Loading Overlay
              if (provider.isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = Provider.of<ShoppingProvider>(context, listen: false);
    bool success = false;

    if (isEditing) {
      // Update existing item
      final request = UpdateShoppingItemRequest(
        name: _nameController.text.trim(),
        quantity: int.parse(_quantityController.text),
        unit: _unitController.text.trim().isEmpty ? 'pieces' : _unitController.text.trim(),
        estimatedPrice: double.tryParse(_estimatedPriceController.text) ?? 0.0,
        notes: _notesController.text.trim(),
        priority: _selectedPriority,
      );

      success = await provider.updateShoppingItem(
        widget.shoppingId,
        widget.item!.id,
        request,
      );
    } else {
      // Create new item
      final request = CreateShoppingItemRequest(
        name: _nameController.text.trim(),
        quantity: int.parse(_quantityController.text),
        unit: _unitController.text.trim().isEmpty ? 'pieces' : _unitController.text.trim(),
        estimatedPrice: double.tryParse(_estimatedPriceController.text) ?? 0.0,
        notes: _notesController.text.trim(),
        priority: _selectedPriority,
      );

      success = await provider.createShoppingItem(widget.shoppingId, request);
    }

    if (success) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? 'Item updated successfully' : 'Item added successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.error.isNotEmpty 
                ? provider.error 
                : 'Failed to ${isEditing ? 'update' : 'add'} item',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}