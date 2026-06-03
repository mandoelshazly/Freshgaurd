import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/food_item.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../widgets/food_card.dart';
import 'scan_screen.dart';
import 'add_item_screen.dart';
import 'recipe_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  final _notificationService = NotificationService();
  int _selectedFilter = 0; // 0=All, 1=Fresh, 2=Expiring, 3=Expired

  final List<String> _filterLabels = ['All', 'Fresh', 'Expiring', 'Expired'];

  List<FoodItem> _applyFilter(List<FoodItem> items) {
    switch (_selectedFilter) {
      case 1:
        return items.where((i) => i.status == FoodStatus.fresh).toList();
      case 2:
        return items.where((i) => i.status == FoodStatus.expiringSoon).toList();
      case 3:
        return items.where((i) => i.status == FoodStatus.expired).toList();
      default:
        return items;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.userId;

    return Scaffold(
      backgroundColor: const Color(0xFFF5FAF5),
      body: StreamBuilder<List<FoodItem>>(
        stream: _firestoreService.getFoodItems(userId),
        builder: (context, snapshot) {
          final allItems = snapshot.data ?? [];
          final filteredItems = _applyFilter(allItems);

          // Schedule notifications when items update
          if (allItems.isNotEmpty) {
            _notificationService.scheduleAllNotifications(allItems);
          }

          final freshCount =
              allItems.where((i) => i.status == FoodStatus.fresh).length;
          final expiringCount =
              allItems.where((i) => i.status == FoodStatus.expiringSoon).length;
          final expiredCount =
              allItems.where((i) => i.status == FoodStatus.expired).length;

          return CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 180,
                floating: false,
                pinned: true,
                backgroundColor: const Color(0xFF2E7D32),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'FreshGuard 🥦',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'Track your food freshness',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.restaurant_menu_rounded,
                                          color: Colors.white),
                                      onPressed: () {
                                        final expiring = allItems
                                            .where((i) =>
                                                i.status ==
                                                    FoodStatus.expiringSoon ||
                                                i.status == FoodStatus.expired)
                                            .toList();
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => RecipeScreen(
                                                expiringItems: expiring),
                                          ),
                                        );
                                      },
                                      tooltip: 'Recipe Suggestions',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.logout_rounded,
                                          color: Colors.white),
                                      onPressed: () => _authService.signOut(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Stats row
                            Row(
                              children: [
                                _statChip('🟢 $freshCount Fresh', Colors.white24),
                                const SizedBox(width: 8),
                                _statChip('🟡 $expiringCount Soon', Colors.white24),
                                const SizedBox(width: 8),
                                _statChip('🔴 $expiredCount Expired', Colors.white24),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Filter chips
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        _filterLabels.length,
                        (i) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(
                              _filterLabels[i],
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                color: _selectedFilter == i
                                    ? Colors.white
                                    : const Color(0xFF2E7D32),
                              ),
                            ),
                            selected: _selectedFilter == i,
                            onSelected: (_) =>
                                setState(() => _selectedFilter = i),
                            backgroundColor: Colors.white,
                            selectedColor: const Color(0xFF2E7D32),
                            checkmarkColor: Colors.white,
                            side: const BorderSide(color: Color(0xFF4CAF50)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Food list
              if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF4CAF50),
                    ),
                  ),
                )
              else if (filteredItems.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🍽️', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        Text(
                          allItems.isEmpty
                              ? 'No food items yet'
                              : 'No items in this category',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap + to scan or add a food item',
                          style: GoogleFonts.poppins(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = filteredItems[index];
                      return FoodCard(
                        item: item,
                        onDelete: () => _confirmDelete(item),
                      );
                    },
                    childCount: filteredItems.length,
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'manual',
            mini: true,
            backgroundColor: Colors.white,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddItemScreen()),
            ),
            child: const Icon(Icons.edit_rounded, color: Color(0xFF2E7D32)),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'scan',
            backgroundColor: const Color(0xFF2E7D32),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScanScreen()),
            ),
            icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
            label: Text(
              'Scan Item',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String label, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(FoodItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Item'),
        content: Text('Remove "${item.name}" from your list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _firestoreService.deleteFoodItem(item.id);
    }
  }
}
