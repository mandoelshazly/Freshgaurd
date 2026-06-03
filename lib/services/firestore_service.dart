import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _items => _db.collection('food_items');

  Stream<List<FoodItem>> getFoodItems(String userId) {
    return _items
        .where('userId', isEqualTo: userId)
        .orderBy('expiryDate')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                FoodItem.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  Future<void> addFoodItem(FoodItem item) async {
    await _items.add(item.toMap());
  }

  Future<void> deleteFoodItem(String id) async {
    await _items.doc(id).delete();
  }

  Future<void> updateFoodItem(FoodItem item) async {
    await _items.doc(item.id).update(item.toMap());
  }
}
