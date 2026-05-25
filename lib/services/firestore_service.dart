import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/favorite_item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ────────────────────────────────────────
  //  PRODUCTS — Exercise 2
  // ────────────────────────────────────────

  /// Stream all products from "products" collection in real time
  Stream<List<ProductModel>> getProductsStream() {
    return _db
        .collection('products')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromDoc(doc.id, doc.data()))
          .toList();
    });
  }

  /// Get products once (no real-time) — used for checking if collection is empty
  Future<List<ProductModel>> getProductsOnce() async {
    final snapshot = await _db.collection('products').get();
    return snapshot.docs
        .map((doc) => ProductModel.fromDoc(doc.id, doc.data()))
        .toList();
  }

  /// Check if the "products" collection has any documents
  Future<bool> hasProducts() async {
    final snapshot = await _db.collection('products').limit(1).get();
    return snapshot.docs.isNotEmpty;
  }

  /// Add a single product to Firestore
  Future<void> addProduct(ProductModel product) async {
    await _db.collection('products').add(product.toMap());
  }

  /// Set a product with a specific document ID
  Future<void> setProduct(String docId, ProductModel product) async {
    await _db.collection('products').doc(docId).set(product.toMap());
  }

  /// Batch upload a list of products to Firestore
  /// Uses WriteBatch for atomic, efficient bulk insert
  /// Each product is stored with document ID = "product_{id}"
  Future<void> batchUploadProducts(List<ProductModel> products) async {
    const int batchSize = 500; // Firestore batch limit is 500

    for (int i = 0; i < products.length; i += batchSize) {
      final batch = _db.batch();
      final end = (i + batchSize > products.length)
          ? products.length
          : i + batchSize;

      for (int j = i; j < end; j++) {
        final product = products[j];
        final docRef = _db
            .collection('products')
            .doc('product_${product.id}');
        batch.set(docRef, product.toMap());
      }

      await batch.commit();
    }
  }

  /// Update specific fields of a product
  Future<void> updateProduct(String docId, Map<String, dynamic> data) async {
    await _db.collection('products').doc(docId).update(data);
  }

  /// Delete a product document
  Future<void> deleteProduct(String docId) async {
    await _db.collection('products').doc(docId).delete();
  }

  /// Delete ALL products in the "products" collection (for re-migration)
  Future<void> deleteAllProducts() async {
    final snapshot = await _db.collection('products').get();
    const int batchSize = 500;

    for (int i = 0; i < snapshot.docs.length; i += batchSize) {
      final batch = _db.batch();
      final end = (i + batchSize > snapshot.docs.length)
          ? snapshot.docs.length
          : i + batchSize;

      for (int j = i; j < end; j++) {
        batch.delete(snapshot.docs[j].reference);
      }

      await batch.commit();
    }
  }

  // ────────────────────────────────────────
  //  PER-USER FAVORITES — Exercise 3
  // ────────────────────────────────────────

  /// Path: users/{userId}/favorites
  CollectionReference _favoritesRef(String userId) {
    return _db.collection('users').doc(userId).collection('favorites');
  }

  /// Stream user favorites in real time
  Stream<List<FavoriteItem>> getFavoritesStream(String userId) {
    return _favoritesRef(userId).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => FavoriteItem.fromDoc(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  /// Add a product to user favorites using set()
  Future<void> addFavorite(String userId, FavoriteItem item) async {
    await _favoritesRef(userId).doc(item.productId.toString()).set(item.toMap());
  }

  /// Update an existing favorite using update()
  Future<void> updateFavorite(String userId, int productId, Map<String, dynamic> data) async {
    await _favoritesRef(userId).doc(productId.toString()).update(data);
  }

  /// Remove a favorite using delete()
  Future<void> removeFavorite(String userId, int productId) async {
    await _favoritesRef(userId).doc(productId.toString()).delete();
  }
}