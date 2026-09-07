import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    this.category,
    this.description,
  });

  final String id;
  final String title;
  final double price;
  final String imageUrl;
  final String? category;
  final String? description;

  factory ShopProduct.fromMap(Map<String, dynamic> map, String id) {
    return ShopProduct(
      id: id,
      title: map['title'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      imageUrl: map['imageUrl'] as String? ?? '',
      category: map['category'] as String?,
      description: map['description'] as String?,
    );
  }
}

class ShopRepository {
  ShopRepository({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  Stream<List<ShopProduct>> watchProducts({int limit = 30}) {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) => ShopProduct.fromMap(document.data(), document.id))
              .toList(),
        );
  }

  Stream<List<Map<String, dynamic>>> watchCart(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .collection('cart')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());

  Stream<List<ShopProduct>> watchFavorites(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .collection('favorites')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ShopProduct.fromMap(doc.data(), doc.id))
          .toList());

  Future<void> addToCart({
    required String userId,
    required ShopProduct product,
    int quantity = 1,
  }) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(product.id)
        .set({
      'productId': product.id,
      'title': product.title,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'quantity': quantity,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> setCartQuantity({
    required String userId,
    required String productId,
    required int quantity,
  }) {
    final reference = _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(productId);
    if (quantity <= 0) return reference.delete();
    return reference.update({
      'quantity': quantity,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> checkout(String userId, List<Map<String, dynamic>> items) async {
    if (items.isEmpty) return;
    final total = items.fold<double>(
      0,
      (sum, item) => sum +
          ((item['price'] as num?)?.toDouble() ?? 0) *
              ((item['quantity'] as num?)?.toInt() ?? 0),
    );
    final batch = _firestore.batch();
    final order = _firestore.collection('users').doc(userId).collection('orders').doc();
    batch.set(order, {
      'userId': userId,
      'items': items,
      'total': total,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    for (final item in items) {
      batch.delete(_firestore.collection('users').doc(userId).collection('cart').doc(item['id'] as String));
    }
    await batch.commit();
  }

  Future<void> setFavorite({
    required String userId,
    required ShopProduct product,
    required bool isFavorite,
  }) {
    final reference = _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(product.id);
    if (!isFavorite) return reference.delete();
    return reference.set({
      'productId': product.id,
      'title': product.title,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> uploadProfileImage({
    required String userId,
    required List<int> bytes,
    required String fileExtension,
  }) async {
    final reference = _storage.ref('users/$userId/profile/profile.$fileExtension');
    await reference.putData(Uint8List.fromList(bytes));
    final photoUrl = await reference.getDownloadURL();
    await _firestore.collection('users').doc(userId).set({
      'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return photoUrl;
  }

  Future<void> createOrder({
    required String userId,
    required List<Map<String, dynamic>> items,
    required double total,
  }) {
    return _firestore.collection('users').doc(userId).collection('orders').add({
      'userId': userId,
      'items': items,
      'total': total,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
