import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/favorite_item.dart';
import '../services/firestore_service.dart';
import '../services/local_storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final LocalStorageService _localStorage = LocalStorageService();

  final Set<int> _favoriteIds = {};
  List<FavoriteItem> _favoriteDetails = [];

  Set<int> get favoriteIds => {..._favoriteIds};
  List<FavoriteItem> get favoriteDetails => [..._favoriteDetails];

  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  String? _currentUserId;
  StreamSubscription<List<FavoriteItem>>? _favoritesSubscription;

  /// Load favorites — uses Firestore if userId provided, else local storage
  Future<void> loadFavorites({String? userId}) async {
    _favoritesSubscription?.cancel();
    _currentUserId = userId;

    if (userId != null && userId.isNotEmpty) {
      // ── Firestore real-time stream ──
      _favoritesSubscription =
          _firestoreService.getFavoritesStream(userId).listen((favorites) {
        _favoriteDetails = favorites;
        _favoriteIds.clear();
        for (final fav in favorites) {
          _favoriteIds.add(fav.productId);
        }
        notifyListeners();
      });
    } else {
      // ── Fallback to local storage ──
      final saved = await _localStorage.loadFavorites();
      _favoriteDetails = saved;
      _favoriteIds.clear();
      for (final fav in saved) {
        _favoriteIds.add(fav.productId);
      }
      notifyListeners();
    }
  }

  /// Toggle favorite — updates Firestore and/or local storage
  Future<void> toggleFavorite(ProductModel product) async {
    final wasFavorite = _favoriteIds.contains(product.id);

    // Optimistic UI update
    if (wasFavorite) {
      _favoriteIds.remove(product.id);
      _favoriteDetails.removeWhere((f) => f.productId == product.id);
    } else {
      _favoriteIds.add(product.id);
      _favoriteDetails.add(FavoriteItem(
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.image,
        category: product.category,
        description: product.description,
      ));
    }
    notifyListeners();

    // Persist to Firestore if user is signed in
    if (_currentUserId != null) {
      try {
        if (wasFavorite) {
          await _firestoreService.removeFavorite(_currentUserId!, product.id);
        } else {
          final item = FavoriteItem(
            productId: product.id,
            title: product.title,
            price: product.price,
            image: product.image,
            category: product.category,
            description: product.description,
          );
          await _firestoreService.addFavorite(_currentUserId!, item);
        }
      } catch (_) {
        // Revert on failure
        if (wasFavorite) {
          _favoriteIds.add(product.id);
          _favoriteDetails.add(FavoriteItem(
            productId: product.id,
            title: product.title,
            price: product.price,
            image: product.image,
            category: product.category,
            description: product.description,
          ));
        } else {
          _favoriteIds.remove(product.id);
          _favoriteDetails.removeWhere((f) => f.productId == product.id);
        }
        notifyListeners();
      }
    }

    await _persistFavoritesLocally();
  }

  Future<void> _persistFavoritesLocally() async {
    try {
      await _localStorage.saveFavorites(_favoriteDetails);
    } catch (_) {}
  }

  void clear() {
    _favoritesSubscription?.cancel();
    _favoritesSubscription = null;
    _currentUserId = null;
    _favoriteIds.clear();
    _favoriteDetails.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _favoritesSubscription?.cancel();
    super.dispose();
  }
}