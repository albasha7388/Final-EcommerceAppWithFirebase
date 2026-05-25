import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/category_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/loading_widget.dart';
import '../widgets/offline_banner.dart';
import '../widgets/empty_state_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  int _getCrossAxisCount(double width) {
    if (width < 360) return 1;
    if (width < 600) return 2;
    if (width < 900) return 3;
    if (width < 1200) return 4;
    return 5;
  }

  double _getChildAspectRatio(double width, double height) {
    if (width < 360) return 0.72;
    if (width < 600) return 0.60;
    if (width < 900) return 0.56;
    return 0.52;
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final cartProvider = context.watch<CartProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final titleFont = screenWidth < 360 ? 18.0 : (screenWidth < 600 ? 22.0 : 26.0);
    final hPadding = screenWidth * 0.03;

    // Filter products by selected category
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
          // ── Modern SliverAppBar ──
          SliverAppBar(
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            title: Text('ShopEase',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: titleFont,
                  color: const Color(0xFF1A1A2E),
                  letterSpacing: -0.5,
                )),
            actions: [
              // Migrate to Cloud button
              IconButton(
                icon: const Icon(Icons.cloud_upload_outlined,
                    color: Color(0xFF6C63FF)),
                tooltip: 'Migrate Products to Firestore',
                onPressed: productProvider.isMigrating
                    ? null
                    : () => _showMigrationDialog(context),
              ),
              // Cart badge
              Padding(
                padding: EdgeInsets.only(right: screenWidth * 0.01),
                child: Badge(
                  isLabelVisible: cartProvider.itemCount > 0,
                  label: Text('${cartProvider.itemCount}'),
                  backgroundColor: const Color(0xFF6C63FF),
                  child: IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined,
                        color: Color(0xFF1A1A2E)),
                    onPressed: () {
                      DefaultTabController.of(context).animateTo(2);
                    },
                  ),
                ),
              ),
              // Logout button
              IconButton(
                icon: const Icon(Icons.logout, color: Color(0xFF1A1A2E)),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      title: const Text('Sign Out'),
                      content: const Text(
                          'Are you sure you want to sign out?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.read<AuthProvider>().signOut();
                          },
                          child: const Text('Sign Out',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),

          // ── Migration Status Banner ──
          if (productProvider.isMigrating ||
              productProvider.migrationStatus.isNotEmpty)
            SliverToBoxAdapter(
              child: _MigrationBanner(
                isMigrating: productProvider.isMigrating,
                status: productProvider.migrationStatus,
                hasMigrated: productProvider.hasMigrated,
              ),
            ),

          // ── Offline Banner ──
          if (productProvider.isOffline)
            const SliverToBoxAdapter(child: OfflineBanner()),

          // ── Category Filter Bar ──
          if (productProvider.status == ProductStatus.loaded)
            SliverToBoxAdapter(
              child: CategoryFilterBar(
                  categories: productProvider.categories),
            ),

          // ── Loading State ──
          if (productProvider.status == ProductStatus.loading)
            SliverFillRemaining(
              child: LoadingWidget(message: 'Fetching products...'),
            ),

          // ── Error State ──
          if (productProvider.status == ProductStatus.error)
            SliverFillRemaining(
              child: EmptyStateWidget(
                icon: Icons.error_outline,
                title: 'Something went wrong',
                subtitle: productProvider.errorMessage,
              ),
            ),

          // ── Products Grid ──
          if (productProvider.status == ProductStatus.loaded)
            filteredProducts.isEmpty
                ? SliverFillRemaining(
                    child: EmptyStateWidget(
                      icon: Icons.search_off,
                      title: 'No products found',
                      subtitle:
                          'No products available in "$selectedCat" category',
                    ),
                  )
                : SliverPadding(
                    padding: EdgeInsets.all(hPadding),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _getCrossAxisCount(screenWidth),
                        childAspectRatio:
                            _getChildAspectRatio(screenWidth, screenHeight),
                        crossAxisSpacing: screenWidth * 0.025,
                        mainAxisSpacing: screenWidth * 0.025,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            ProductCard(product: filteredProducts[index]),
                        childCount: filteredProducts.length,
                      ),
                    ),
                  ),
        ],
      ),
    );
  }

  /// Show the migration confirmation dialog
  void _showMigrationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_upload,
                  color: Color(0xFF6C63FF), size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Migrate to Firestore')),
          ],
        ),
        content: const Text(
          'This will fetch all products from the FakeStore API and upload them '
          'to your Firestore "products" collection. Any existing Firestore '
          'products will be replaced.\n\n'
          'After migration, Firestore becomes the primary data source with '
          'real-time updates.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await context
                  .read<ProductProvider>()
                  .migrateToFirestore();
              if (context.mounted) {
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result),
                    duration: const Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Migrate'),
          ),
        ],
      ),
    );
  }
}

/// Banner widget that shows migration progress/status
class _MigrationBanner extends StatelessWidget {
  final bool isMigrating;
  final String status;
  final bool hasMigrated;

  const _MigrationBanner({
    required this.isMigrating,
    required this.status,
    required this.hasMigrated,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSuccess = hasMigrated && !isMigrating;
    final isError = status.contains('failed') && !isMigrating;

    Color bgColor;
    Color textColor;
    IconData icon;

    if (isMigrating) {
      bgColor = const Color(0xFF6C63FF).withValues(alpha: 0.08);
      textColor = const Color(0xFF6C63FF);
      icon = Icons.cloud_sync;
    } else if (isSuccess) {
      bgColor = Colors.green.withValues(alpha: 0.08);
      textColor = Colors.green.shade700;
      icon = Icons.cloud_done;
    } else if (isError) {
      bgColor = Colors.red.withValues(alpha: 0.08);
      textColor = Colors.red.shade700;
      icon = Icons.cloud_off;
    } else {
      bgColor = const Color(0xFF6C63FF).withValues(alpha: 0.08);
      textColor = const Color(0xFF6C63FF);
      icon = Icons.cloud_upload_outlined;
    }

    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.03, vertical: 8),
      padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (isMigrating)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: textColor,
              ),
            )
          else
            Icon(icon, color: textColor, size: 20),
          SizedBox(width: screenWidth * 0.025),
          Expanded(
            child: Text(
              status,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}