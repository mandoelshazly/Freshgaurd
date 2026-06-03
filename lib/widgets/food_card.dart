import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../models/food_item.dart';

class FoodCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  const FoodCard({
    super.key,
    required this.item,
    required this.onDelete,
    this.onTap,
  });

  Color get _statusColor {
    switch (item.status) {
      case FoodStatus.fresh:
        return const Color(0xFF4CAF50);
      case FoodStatus.expiringSoon:
        return const Color(0xFFFF9800);
      case FoodStatus.expired:
        return const Color(0xFFF44336);
    }
  }

  IconData get _statusIcon {
    switch (item.status) {
      case FoodStatus.fresh:
        return Icons.check_circle_rounded;
      case FoodStatus.expiringSoon:
        return Icons.warning_amber_rounded;
      case FoodStatus.expired:
        return Icons.cancel_rounded;
    }
  }

  String get _categoryEmoji {
    final cat = (item.category ?? '').toLowerCase();
    if (cat.contains('dairy')) return '🥛';
    if (cat.contains('meat') || cat.contains('chicken') || cat.contains('fish')) return '🥩';
    if (cat.contains('vegetable') || cat.contains('veggie')) return '🥦';
    if (cat.contains('fruit')) return '🍎';
    if (cat.contains('bread') || cat.contains('bakery')) return '🍞';
    if (cat.contains('frozen')) return '🧊';
    if (cat.contains('beverage') || cat.contains('drink')) return '🥤';
    return '🍽️';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: const Color(0xFFF44336),
              foregroundColor: Colors.white,
              icon: Icons.delete_rounded,
              label: 'Delete',
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _statusColor.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _statusColor.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Category emoji circle
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        _categoryEmoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Expires: ${DateFormat('MMM dd, yyyy').format(item.expiryDate)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Icon(_statusIcon, color: _statusColor, size: 20),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.daysLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
