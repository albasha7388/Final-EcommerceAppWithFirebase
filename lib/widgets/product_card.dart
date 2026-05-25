import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/favorites_provider.dart';
import '../providers/cart_provider.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final titleFont = screenWidth < 360 ? 11.0 : (screenWidth < 600 ? 13.0 : 15.0);
    final categoryFont = screenWidth < 360 ? 9.0 : (screenWidth < 600 ? 10.0 : 11.0);
    final priceFont = screenWidth < 360 ? 12.0 : (screenWidth < 600 ? 14.0 : 16.0);
    final hPad = screenWidth * 0.025;
    final vPad = screenHeight * 0.006;
    final iconSize = screenWidth < 360 ? 18.0 : (screenWidth < 600 ? 20.0 : 22.0);
    final btnIconSize = screenWidth < 360 ? 12.0 : 14.0;
    final btnHeight = screenWidth < 360 ? 28.0 : (screenWidth < 600 ? 32.0 : 36.0);
    final cardRadius = screenWidth < 360 ? 12.0 : 16.0;
    final btnRadius = screenWidth < 360 ? 8.0 : 10.0;

    final isFav = context.select<FavoritesProvider, bool>(
      (prov) => prov.isFavorite(product.id),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(cardRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: const Color(0xFFF5F5F7),
                      child: Image.network(
                        product.image,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                              child: CircularProgressIndicator(strokeWidth: 2));
                        },
                        errorBuilder: (_, _, _) => Container(
                          color: Colors.grey[200],
                          child: Icon(Icons.image_not_supported,
                              size: screenWidth * 0.08, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: screenWidth * 0.015,
                    right: screenWidth * 0.015,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () =>
                            context.read<FavoritesProvider>().toggleFavorite(product),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.015),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : Colors.grey[400],
                            size: iconSize,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: titleFont,
                        color: const Color(0xFF1A1A2E),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: screenHeight * 0.003),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.015,
                        vertical: screenHeight * 0.002,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.category.toUpperCase(),
                        style: TextStyle(
                          color: const Color(0xFF6C63FF),
                          fontSize: categoryFont * 0.85,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: priceFont,
                            color: const Color(0xFF6C63FF),
                          ),
                        ),
                        SizedBox(
                          height: btnHeight,
                          child: ElevatedButton(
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
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.025),
                              backgroundColor: const Color(0xFF6C63FF),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(btnRadius),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_shopping_cart, size: btnIconSize),
                                SizedBox(width: screenWidth * 0.01),
                                Text('Add', style: TextStyle(fontSize: categoryFont * 0.95)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}