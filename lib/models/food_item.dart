import 'package:cloud_firestore/cloud_firestore.dart';

enum FoodStatus { fresh, expiringSoon, expired }

class FoodItem {
  final String id;
  final String name;
  final DateTime expiryDate;
  final DateTime addedDate;
  final String? category;
  final String? imageUrl;
  final String userId;

  FoodItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.addedDate,
    this.category,
    this.imageUrl,
    required this.userId,
  });

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return expiry.difference(today).inDays;
  }

  FoodStatus get status {
    final days = daysRemaining;
    if (days < 0) return FoodStatus.expired;
    if (days <= 3) return FoodStatus.expiringSoon;
    return FoodStatus.fresh;
  }

  String get statusLabel {
    switch (status) {
      case FoodStatus.fresh:
        return 'Fresh';
      case FoodStatus.expiringSoon:
        return 'Expiring Soon';
      case FoodStatus.expired:
        return 'Expired';
    }
  }

  String get daysLabel {
    final days = daysRemaining;
    if (days < 0) return 'Expired ${days.abs()} day${days.abs() == 1 ? '' : 's'} ago';
    if (days == 0) return 'Expires today!';
    if (days == 1) return '1 day left';
    return '$days days left';
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'expiryDate': Timestamp.fromDate(expiryDate),
      'addedDate': Timestamp.fromDate(addedDate),
      'category': category,
      'imageUrl': imageUrl,
      'userId': userId,
    };
  }

  factory FoodItem.fromMap(String id, Map<String, dynamic> map) {
    return FoodItem(
      id: id,
      name: map['name'] ?? '',
      expiryDate: (map['expiryDate'] as Timestamp).toDate(),
      addedDate: (map['addedDate'] as Timestamp).toDate(),
      category: map['category'],
      imageUrl: map['imageUrl'],
      userId: map['userId'] ?? '',
    );
  }

  FoodItem copyWith({
    String? id,
    String? name,
    DateTime? expiryDate,
    DateTime? addedDate,
    String? category,
    String? imageUrl,
    String? userId,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      expiryDate: expiryDate ?? this.expiryDate,
      addedDate: addedDate ?? this.addedDate,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      userId: userId ?? this.userId,
    );
  }
}
