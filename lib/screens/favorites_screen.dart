import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/empty_state_widget.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();
    final screenWidth = MediaQuery.of(context).size.width;

    final titleFont = screenWidth < 360 ? 18.0 : (screenWidth < 600 ? 22.0 : 26.0);

    // Get full product data for favorited items
    final favoriteProducts = productProvider.products
        .where((p) => favoritesProvider.isFavorite(p.id))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            title: Text('Favorites',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: titleFont,
                  color: const Color(0xFF1A1A2E),
                )),
          ),

          favoriteProducts.isEmpty
              ? SliverFillRemaining(
                  child: EmptyStateWidget(
                    icon: Icons.favorite_border,
                    title: 'No favorites yet',
                    subtitle: 'Tap the heart icon on any product to save it here',
                  ),
                )
              : SliverPadding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _FavoriteCard(product: favoriteProducts[index]),
                      childCount: favoriteProducts.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final dynamic product;
  const _FavoriteCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final imgSize = screenWidth < 360 ? 64.0 : (screenWidth < 600 ? 80.0 : 100.0);
    final nameFont = screenWidth < 360 ? 13.0 : (screenWidth < 600 ? 15.0 : 17.0);
    final catFont = screenWidth < 360 ? 10.0 : (screenWidth < 600 ? 11.0 : 12.0);
    final priceFont = screenWidth < 360 ? 14.0 : (screenWidth < 600 ? 16.0 : 18.0);
    final iconSize = screenWidth < 360 ? 20.0 : (screenWidth < 600 ? 22.0 : 24.0);
    final cardRadius = screenWidth < 360 ? 12.0 : 16.0;
    final hPad = screenWidth * 0.03;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.012),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(hPad),
        child: Row(
          children: [
            // Image
            Container(
              width: imgSize,
              height: imgSize,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(product.image as String,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey)),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title as String,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: nameFont,
                          color: const Color(0xFF1A1A2E)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  SizedBox(height: screenHeight * 0.005),
                  Text(product.category as String,
                      style: TextStyle(
                          color: Colors.grey[500], fontSize: catFont)),
                  SizedBox(height: screenHeight * 0.008),
                  Text('\$${(product.price as double).toStringAsFixed(2)}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: priceFont,
                          color: const Color(0xFF6C63FF))),
                ],
              ),
            ),

            // Actions
            Column(
              children: [
                IconButton(
                  icon: Icon(Icons.add_shopping_cart,
                      color: const Color(0xFF6C63FF), size: iconSize),
                  constraints:
                      BoxConstraints(minWidth: iconSize + 8, minHeight: iconSize + 8),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    context.read<CartProvider>().addItem(product);
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.title} added to cart'),
                        duration: const Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.favorite, color: Colors.red, size: iconSize),
                  constraints:
                      BoxConstraints(minWidth: iconSize + 8, minHeight: iconSize + 8),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    context
                        .read<FavoritesProvider>()
                        .toggleFavorite(product);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}