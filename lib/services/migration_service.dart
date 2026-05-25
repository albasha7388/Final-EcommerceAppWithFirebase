import '../models/product_model.dart';
import '../services/firestore_service.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

/// One-time migration service: fetches products from the FakeStore API
/// (or local cache) and uploads them to the Firestore "products" collection.
///
/// After migration, Firestore becomes the single source of truth.
/// This service should NOT be used again once the data is in Firestore.
class MigrationService {
  final FirestoreService _firestoreService = FirestoreService();
  final ApiService _apiService = ApiService();
  final CacheService _cacheService = CacheService();

  /// Run the full migration pipeline:
  ///   1. Fetch products from API (or local cache as fallback)
  ///   2. Upload all products to Firestore using batch write
  ///   3. Returns the number of migrated products
  Future<int> migrateProductsToFirestore() async {
    // Step 1: Fetch products from API
    List<ProductModel> products = [];

    try {
      products = await _apiService.fetchProducts();
      // Cache them locally as backup
      await _cacheService.cacheProducts(products);
    } catch (_) {
      // API failed — try local cache
      final cached = await _cacheService.loadCachedProducts();
      if (cached != null && cached.isNotEmpty) {
        products = cached;
      } else {
        throw Exception(
          'Cannot migrate: API is unreachable and no local cache exists.',
        );
      }
    }

    if (products.isEmpty) {
      throw Exception('No products found to migrate.');
    }

    // Step 2: Check if Firestore already has products (avoid duplicates)
    final alreadyHasProducts = await _firestoreService.hasProducts();
    if (alreadyHasProducts) {
      // Delete existing products first for a clean migration
      await _firestoreService.deleteAllProducts();
    }

    // Step 3: Batch upload to Firestore
    await _firestoreService.batchUploadProducts(products);

    return products.length;
  }
}