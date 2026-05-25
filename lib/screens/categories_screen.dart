import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/category_provider.dart';

import '../models/product_model.dart';

import '../widgets/category_filter_bar.dart';
import '../widgets/empty_state_widget.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  int _getCrossAxisCount(double width) {
    if (width < 360) return 1;
    if (width < 600) return 2;
    if (width < 900) return 3;
    return 4;
  }

  double _getChildAspectRatio(double width) {
    if (width < 360) return 0.72;
    if (width < 600) return 0.60;
    if (width < 900) return 0.56;
    return 0.52;
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final titleFont =
        screenWidth < 360 ? 18.0 : (screenWidth < 600 ? 22.0 : 26.0);

    final hPadding = screenWidth * 0.03;

    final selectedCat = categoryProvider.selectedCategory;

    final filteredProducts = selectedCat == 'All'
        ? productProvider.products
        : productProvider.products
            .where((p) => p.category == selectedCat)
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),

      body: CustomScrollView(
        slivers: [

          // ───────────────── App Bar ─────────────────
          SliverAppBar(
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,

            title: Text(
              'Categories',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: titleFont,
                color: const Color(0xFF1A1A2E),
              ),
            ),
          ),

          // ───────────────── Categories Filter ─────────────────
          SliverToBoxAdapter(
            child: CategoryFilterBar(
              categories: productProvider.categories,
            ),
          ),

          // ✅ FIXED
          SliverToBoxAdapter(
            child: SizedBox(
              height: screenHeight * 0.01,
            ),
          ),

          // ───────────────── Active Filter Label ─────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: hPadding,
                vertical: screenHeight * 0.005,
              ),

              child: Row(
                children: [

                  Text(
                    selectedCat == 'All'
                        ? 'All Products'
                        : selectedCat
                            .split(' ')
                            .map(
                              (w) =>
                                  w[0].toUpperCase() + w.substring(1),
                            )
                            .join(' '),

                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: screenWidth < 360 ? 14.0 : 18.0,
                      color: const Color(0xFF1A1A2E),
                    ),
                  ),

                  const Spacer(),

                  Text(
                    '${filteredProducts.length} items',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: screenWidth < 360 ? 11.0 : 13.0,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ───────────────── Empty State ─────────────────
          if (filteredProducts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateWidget(
                icon: Icons.category_outlined,
                title: 'No products in this category',
                subtitle:
                    'Try selecting a different category filter',
              ),
            )

          // ───────────────── Products Grid ─────────────────
          else
            SliverPadding(
              padding: EdgeInsets.all(hPadding),

              sliver: SliverGrid(
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      _getCrossAxisCount(screenWidth),

                  childAspectRatio:
                      _getChildAspectRatio(screenWidth),

                  crossAxisSpacing: screenWidth * 0.025,
                  mainAxisSpacing: screenWidth * 0.025,
                ),

                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = filteredProducts[index];

                    return _CategoryProductCard(
                      product: product,
                    );
                  },

                  childCount: filteredProducts.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryProductCard extends StatelessWidget {
  final ProductModel product;

  const _CategoryProductCard({
    required this.product,
  });

  @override
  Widget build(BuildContext context) {

    final screenWidth = MediaQuery.of(context).size.width;

    final titleFont =
        screenWidth < 360 ? 10.0 : (screenWidth < 600 ? 12.0 : 14.0);

    final priceFont =
        screenWidth < 360 ? 11.0 : (screenWidth < 600 ? 13.0 : 15.0);

    final cardRadius =
        screenWidth < 360 ? 12.0 : 16.0;

    final hPad = screenWidth * 0.025;

    final iconSize =
        screenWidth < 360 ? 16.0 : 20.0;

    final isFav = context.select<FavoritesProvider, bool>(
      (prov) => prov.isFavorite(product.id),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(cardRadius),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(cardRadius),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [

            // ───────────────── Image ─────────────────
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

                        loadingBuilder:
                            (_, child, progress) {

                          if (progress == null) {
                            return child;
                          }

                          return const Center(
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          );
                        },

                        errorBuilder:
                            (_, _, _) {

                          return Container(
                            color: Colors.grey[200],

                            child: const Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // ───────────────── Favorite Button ─────────────────
                  Positioned(
                    top: screenWidth * 0.015,
                    right: screenWidth * 0.015,

                    child: Material(
                      color:
                          Colors.white.withValues(alpha: 0.9),

                      borderRadius:
                          BorderRadius.circular(20),

                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(20),

                        onTap: () {
                          context
                              .read<FavoritesProvider>()
                              .toggleFavorite(product);
                        },

                        child: Padding(
                          padding: EdgeInsets.all(
                            screenWidth * 0.015,
                          ),

                          child: Icon(
                            isFav
                                ? Icons.favorite
                                : Icons.favorite_border,

                            color: isFav
                                ? Colors.red
                                : Colors.grey[400],

                            size: iconSize,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ───────────────── Details ─────────────────
            Expanded(
              flex: 3,

              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: hPad,
                  vertical: 4,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      product.title,

                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: titleFont,
                        color:
                            const Color(0xFF1A1A2E),
                      ),
                    ),

                    const Spacer(),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,

                      children: [

                        Text(
                          '\$${product.price.toStringAsFixed(2)}',

                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: priceFont,
                            color:
                                const Color(0xFF6C63FF),
                          ),
                        ),

                        IconButton(
                          icon: const Icon(
                            Icons.add_shopping_cart,
                            color: Color(0xFF6C63FF),
                            size: 20,
                          ),

                          constraints:
                              const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),

                          padding: EdgeInsets.zero,

                          onPressed: () {

                            context
                                .read<CartProvider>()
                                .addItem(product);

                            ScaffoldMessenger.of(context)
                                .clearSnackBars();

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${product.title} added to cart',
                                ),

                                duration:
                                    const Duration(seconds: 1),

                                behavior:
                                    SnackBarBehavior.floating,

                                shape:
                                    RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                              ),
                            );
                          },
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