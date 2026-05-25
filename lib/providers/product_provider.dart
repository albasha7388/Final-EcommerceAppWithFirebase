import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../services/migration_service.dart';

enum ProductStatus { initial, loading, loaded, error }

class ProductProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final ApiService _apiService = ApiService();
  final CacheService _cacheService = CacheService();
  final MigrationService _migrationService = MigrationService();

  List<ProductModel> _products = [];
  List<ProductModel> get products => [..._products];

  ProductStatus _status = ProductStatus.initial;
  ProductStatus get status => _status;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  bool _isOffline = false;
  bool get isOffline => _isOffline;

  // ── Migration state ──
  bool _isMigrating = false;
  bool get isMigrating => _isMigrating;

  String _migrationStatus = '';
  String get migrationStatus => _migrationStatus;

  bool _hasMigrated = false;
  bool get hasMigrated => _hasMigrated;

  // ── Categories ──
  List<String> _categories = [];
  List<String> get categories => [..._categories];

  StreamSubscription<List<ProductModel>>? _productsSubscription;

  /// Initialize: listen to Firestore products stream (real-time)
  /// If Firestore is empty, auto-migrate from API → Firestore
  void initialize() {
    _status = ProductStatus.loading;
    notifyListeners();

    _productsSubscription = _firestoreService.getProductsStream().listen(
      (products) {
        _products = products;
        _categories = _products.map((p) => p.category).toSet().toList()..sort();
        _isOffline = false;

        if (products.isNotEmpty) {
          _status = ProductStatus.loaded;
          _errorMessage = '';
        }
        // If products is empty but we haven't migrated yet, keep loading state
        // The auto-migration check below will handle it
        notifyListeners();
      },
      onError: (error) async {
        // Firestore failed — fallback to API then cache
        await _fallbackLoad();
      },
      onDone: () {},
    );

    // Auto-detect: if Firestore is empty, trigger migration
    _checkAndMigrateIfEmpty();
  }

  /// Check if Firestore "products" collection is empty.
  /// If empty, fetch from API and upload to Firestore (one-time migration).
  Future<void> _checkAndMigrateIfEmpty() async {
    try {
      final hasProducts = await _firestoreService.hasProducts();

      if (!hasProducts && !_isMigrating) {
        _isMigrating = true;
        _migrationStatus = 'Migrating products to Firestore...';
        notifyListeners();

        try {
          final count = await _migrationService.migrateProductsToFirestore();
          _hasMigrated = true;
          _migrationStatus = 'Migrated $count products to Firestore!';
          // The Firestore snapshots stream will automatically pick up
          // the new data and update the UI — no manual refresh needed.
        } catch (e) {
          _migrationStatus = 'Migration failed: ${e.toString()}';
          // Fall back to API/cache if migration fails
          if (_products.isEmpty) {
            await _fallbackLoad();
          }
        } finally {
          _isMigrating = false;
          notifyListeners();
        }
      }
    } catch (_) {
      // Firestore check failed (e.g., no internet) — fall back to API
      if (_products.isEmpty && !_isMigrating) {
        await _fallbackLoad();
      }
    }
  }

  /// Fallback: try API, then cache
  Future<void> _fallbackLoad() async {
    try {
      _isOffline = false;
      final products = await _apiService.fetchProducts();
      _products = products;
      await _cacheService.cacheProducts(products);
      _categories = _products.map((p) => p.category).toSet().toList()..sort();
      _status = ProductStatus.loaded;
      _errorMessage = '';
    } catch (_) {
      final cached = await _cacheService.loadCachedProducts();
      if (cached != null && cached.isNotEmpty) {
        _products = cached;
        _categories = _products.map((p) => p.category).toSet().toList()..sort();
        _isOffline = true;
        _status = ProductStatus.loaded;
        _errorMessage = 'Using cached data — no internet connection';
      } else {
        _status = ProductStatus.error;
        _errorMessage = 'No data available. Please check your connection.';
      }
    }
    notifyListeners();
  }

  /// Manual migration trigger (called from UI button)
  /// Re-fetches from API and uploads to Firestore, replacing existing data
  Future<String> migrateToFirestore() async {
    if (_isMigrating) return 'Migration already in progress';

    _isMigrating = true;
    _migrationStatus = 'Migrating products to Firestore...';
    notifyListeners();

    try {
      final count = await _migrationService.migrateProductsToFirestore();
      _hasMigrated = true;
      _migrationStatus = 'Successfully migrated $count products to Firestore!';
      // The Firestore snapshots stream will auto-update the UI
      return _migrationStatus;
    } catch (e) {
      _migrationStatus = 'Migration failed: ${e.toString()}';
      return _migrationStatus;
    } finally {
      _isMigrating = false;
      notifyListeners();
    }
  }

  /// Refresh products manually
  Future<void> fetchProducts() async {
    await _fallbackLoad();
  }

  /// Get products filtered by category
  List<ProductModel> getByCategory(String category) {
    return _products.where((p) => p.category == category).toList();
  }

  @override
  void dispose() {
    _productsSubscription?.cancel();
    super.dispose();
  }
}