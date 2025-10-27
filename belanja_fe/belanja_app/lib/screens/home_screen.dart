// screens/home_screen.dart - FIXED VERSION with Realtime Item Progress
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/shopping_list_provider.dart';
import '../providers/category_provider.dart';
import '../models/shopping_list.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'category_list_screen.dart';
import 'shopping_list_screen.dart';
import 'shopping_screen.dart';
import 'add_edit_shopping_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load initial data when home screen loads
    _loadInitialData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // This method is called when the app lifecycle state changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh data when app comes back to foreground
      _refreshData();
    }
  }

  void _loadInitialData() {
    Future.microtask(() {
      context.read<ShoppingListProvider>().fetchAllShoppingLists();
      context.read<CategoryProvider>().fetchCategories();
    });
  }

  Future<void> _refreshData() async {
    await context.read<ShoppingListProvider>().fetchAllShoppingLists();
    await context.read<CategoryProvider>().fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeContent(),
          CategoryListScreen(),
          const ShoppingListScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Kategori',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Daftar Belanja',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0 ? FloatingActionButton(
        heroTag: "home_fab",
        onPressed: () => _navigateToAddShoppingList(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ) : null,
    );
  }

  Widget _buildHomeContent() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        
        return RefreshIndicator(
          onRefresh: _refreshData,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 140,
                floating: false,
                pinned: true,
                backgroundColor: Colors.blue,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Halo, ${user?.name?.split(' ').first ?? 'User'}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue, Colors.blueAccent],
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    onPressed: _refreshData,
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white),
                    onPressed: () => _showNotifications(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: () => _showLogoutDialog(context),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    
                      // Active Shopping Lists (In Progress)
                      _buildSectionHeader(
                        'Daftar Belanja',
                        onViewAll: () => setState(() => _currentIndex = 2),
                      ),
                      const SizedBox(height: 12),
                      _buildActiveShoppingLists(),
                      
                      const SizedBox(height: 24),
                      
                      const SizedBox(height: 12),
                      _buildRecentCompletedLists(),
                      
                      const SizedBox(height: 24),
                      
                      const SizedBox(height: 12),
                      _buildQuickActionsGrid(),
                      
                      const SizedBox(height: 24),
                      
                      // Shopping Tips or Categories Preview
                      _buildCategoriesPreview(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onViewAll, bool showViewAll = true}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        if (showViewAll && onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: const Text('Lihat Semua'),
          ),
      ],
    );
  }

  Widget _buildActiveShoppingLists() {
    return Consumer<ShoppingListProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.shoppingLists.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final activeLists = provider.shoppingLists
            .where((list) => list.completed == false)
            .take(3)
            .toList();

        if (activeLists.isEmpty) {
          return _buildEmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Tidak ada daftar belanja aktif',
            subtitle: 'Buat daftar belanja baru untuk mulai berbelanja',
            actionText: 'Buat Daftar Baru',
            onAction: () => _navigateToAddShoppingList(),
          );
        }

        return Column(
          children: activeLists.map((list) => _buildEnhancedShoppingListCard(list)).toList(),
        );
      },
    );
  }

  Widget _buildRecentCompletedLists() {
    return Consumer<ShoppingListProvider>(
      builder: (context, provider, child) {
        final completedLists = provider.shoppingLists
            .where((list) => list.completed == true)
            .take(2)
            .toList();

        if (completedLists.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'Belum ada daftar yang selesai',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return Column(
          children: completedLists.map((list) => _buildCompletedListCard(list)).toList(),
        );
      },
    );
  }

  // FIXED: Enhanced item calculation with better error handling and realtime updates
  Widget _buildEnhancedShoppingListCard(ShoppingList list) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Stack(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade50,
              child: Icon(
                Icons.shopping_cart,
                color: Colors.blue,
                size: 20,
              ),
            ),
            Consumer<ShoppingListProvider>(
              builder: (context, provider, child) {
                final itemStats = _calculateItemStats(list);
                final purchasedItems = itemStats['purchased'] ?? 0;
                if (purchasedItems > 0) {
                  return Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        title: Text(
          list.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Consumer<ShoppingListProvider>(
          builder: (context, provider, child) {
            final itemStats = _calculateItemStats(list);
            final totalItems = itemStats['total'] ?? 0;
            final purchasedItems = itemStats['purchased'] ?? 0;
            final progress = totalItems > 0 ? purchasedItems / totalItems : 0.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '$purchasedItems dari $totalItems item dibeli',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress == 1.0 ? Colors.green : Colors.blue,
                  ),
                ),
              ],
            );
          },
        ),
        trailing: Consumer<ShoppingListProvider>(
          builder: (context, provider, child) {
            final itemStats = _calculateItemStats(list);
            final totalItems = itemStats['total'] ?? 0;
            final purchasedItems = itemStats['purchased'] ?? 0;
            final progress = totalItems > 0 ? purchasedItems / totalItems : 0.0;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: progress == 1.0 ? Colors.green : Colors.blue,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right),
              ],
            );
          },
        ),
        onTap: () => _navigateToShoppingDetail(list.id),
      ),
    );
  }

  // FIXED: Improved item calculation function with better error handling
  Map<String, int> _calculateItemStats(ShoppingList list) {
    int totalItems = 0;
    int purchasedItems = 0;

    try {
      final items = list.items;
      if (items != null && items.isNotEmpty) {
        totalItems = items.length;
        
        for (final item in items) {
          if (item != null) {
            // Handle different data types for purchased field
            dynamic purchased;
            
            if (item is Map<String, dynamic>) {
              purchased = item['purchased'];
            } else if (item is Map) {
              purchased = item['purchased'];
            } else {
              // If item has a purchased property (for object types)
              try {
                purchased = (item as dynamic).purchased;
              } catch (e) {
                purchased = false;
              }
            }
            
            // Check if item is purchased (handle different data types)
            bool isPurchased = false;
            if (purchased is bool) {
              isPurchased = purchased;
            } else if (purchased is int) {
              isPurchased = purchased == 1;
            } else if (purchased is String) {
              isPurchased = purchased == '1' || purchased.toLowerCase() == 'true';
            }
            
            if (isPurchased) {
              purchasedItems++;
            }
          }
        }
      }
    } catch (e) {
      // Log error but don't crash the UI
      debugPrint('Error calculating item stats for list ${list.id}: $e');
      // Return safe defaults
      totalItems = list.items?.length ?? 0;
      purchasedItems = 0;
    }

    return {
      'total': totalItems,
      'purchased': purchasedItems,
    };
  }

  Widget _buildCompletedListCard(ShoppingList list) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          radius: 16,
          child: Icon(
            Icons.check,
            color: Colors.white,
            size: 16,
          ),
        ),
        title: Text(
          list.name,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          '${list.items?.length ?? 0} item - Selesai',
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        trailing: Text(
          'Selesai',
          style: TextStyle(
            fontSize: 11,
            color: Colors.green.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: () => _navigateToShoppingDetail(list.id),
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            icon: Icons.add_shopping_cart,
            label: 'Buat Daftar Baru',
            color: Colors.blue,
            onTap: () => _navigateToAddShoppingList(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            icon: Icons.category,
            label: 'Kelola Kategori',
            color: Colors.purple,
            onTap: () => setState(() => _currentIndex = 1),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 80,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesPreview() {
    return Consumer<CategoryProvider>(
      builder: (context, provider, child) {
        if (provider.categories.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'Kategori Favorit',
              onViewAll: () => setState(() => _currentIndex = 1),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: provider.categories.take(5).length,
                itemBuilder: (context, index) {
                  final category = provider.categories[index];
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(
                        category.name ?? 'Kategori',
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Colors.blue.shade50,
                      side: BorderSide(color: Colors.blue.shade200),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onAction,
              child: Text(actionText),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAddShoppingList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditShoppingListScreen(),
      ),
    ).then((_) {
      // Refresh data when returning from add screen
      _refreshData();
    });
  }

  void _navigateToShoppingDetail(int shoppingId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ShoppingScreen(shoppingId: shoppingId),
      ),
    ).then((_) {
      // Refresh data when returning from shopping screen
      _refreshData();
    });
  }

  void _showNotifications(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur notifikasi akan segera hadir')),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return TextButton(
                  onPressed: authProvider.isLoading
                      ? null
                      : () async {
                          Navigator.of(context).pop();
                          await authProvider.logout();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginScreen()),
                              (route) => false,
                            );
                          }
                        },
                  child: authProvider.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Logout'),
                );
              },
            ),
          ],
        );
      },
    );
  }
}