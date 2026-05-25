import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/product_model.dart';

class CacheService {
  static const String _cacheFileName = 'products_cache.json';

  Future<File> _getCacheFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_cacheFileName');
  }

  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final file = await _getCacheFile();
      final jsonString = ProductModel.toJsonList(products);
      await file.writeAsString(jsonString);
    } catch (_) {}
  }

  Future<List<ProductModel>?> loadCachedProducts() async {
    try {
      final file = await _getCacheFile();
      if (!await file.exists()) return null;
      final jsonString = await file.readAsString();
      if (jsonString.isEmpty) return null;
      return ProductModel.fromJsonList(jsonString);
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasCache() async {
    try {
      final file = await _getCacheFile();
      return await file.exists();
    } catch (_) {
      return false;
    }
  }

  Future<void> clearCache() async {
    try {
      final file = await _getCacheFile();
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}