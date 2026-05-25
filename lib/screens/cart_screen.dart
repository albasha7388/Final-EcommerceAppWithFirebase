import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/empty_state_widget.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final titleFont = screenWidth < 360 ? 18.0 : (screenWidth < 600 ? 22.0 : 26.0);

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
            title: Text('My Cart',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: titleFont,
                  color: const Color(0xFF1A1A2E),
                )),
            actions: [
              if (cart.items.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined,
                      color: Colors.redAccent),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        title: const Text('Clear Cart'),
                        content: const Text(
                            'Are you sure you want to remove all items from your cart?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              cart.clearCart();
                              Navigator.pop(ctx);
                            },
                            child: const Text('Clear',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),

          cart.items.isEmpty
              ? SliverFillRemaining(
                  child: EmptyStateWidget(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Your cart is empty',
                    subtitle: 'Start adding products from the home screen',
                  ),
                )
              : SliverPadding(
                  padding: EdgeInsets.only(
                    left: screenWidth * 0.03,
                    right: screenWidth * 0.03,
                    top: screenHeight * 0.01,
                    bottom: screenHeight * 0.28,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _CartItemCard(itemIndex: index),
                      childCount: cart.items.length,
                    ),
                  ),
                ),
        ],
      ),
      bottomSheet: cart.items.isEmpty ? null : _CartTotalSection(cart: cart),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final int itemIndex;
  const _CartItemCard({required this.itemIndex});

  @override
  Widget build(BuildContext context) {
    final item = context.watch<CartProvider>().items[itemIndex];
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final imgSize = screenWidth < 360 ? 56.0 : (screenWidth < 600 ? 72.0 : 90.0);
    final nameFont = screenWidth < 360 ? 12.0 : (screenWidth < 600 ? 14.0 : 16.0);
    final priceFont = screenWidth < 360 ? 10.0 : (screenWidth < 600 ? 12.0 : 13.0);
    final subtotalFont = screenWidth < 360 ? 13.0 : (screenWidth < 600 ? 15.0 : 17.0);
    final qtyFont = screenWidth < 360 ? 13.0 : (screenWidth < 600 ? 15.0 : 17.0);
    final iconSize = screenWidth < 360 ? 20.0 : (screenWidth < 600 ? 22.0 : 24.0);
    final hPad = screenWidth * 0.03;
    final cardRadius = screenWidth < 360 ? 12.0 : 16.0;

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
                child: Image.network(item.product.image,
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
                  Text(item.product.title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: nameFont,
                          color: const Color(0xFF1A1A2E)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  SizedBox(height: screenHeight * 0.004),
                  Text('\$${item.product.price.toStringAsFixed(2)} each',
                      style: TextStyle(
                          color: Colors.grey[500], fontSize: priceFont)),
                  SizedBox(height: screenHeight * 0.006),
                  Text('Subtotal: \$${item.subtotal.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6C63FF),
                          fontSize: subtotalFont)),
                ],
              ),
            ),

            // Quantity Controls
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_up,
                        color: const Color(0xFF6C63FF), size: iconSize),
                    constraints:
                        BoxConstraints(minWidth: iconSize + 4, minHeight: iconSize),
                    padding: EdgeInsets.zero,
                    onPressed: () => context
                        .read<CartProvider>()
                        .incrementQuantity(item.product.id),
                  ),
                  Text('${item.quantity}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: qtyFont,
                          color: const Color(0xFF1A1A2E))),
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_down,
                        color: const Color(0xFF6C63FF), size: iconSize),
                    constraints:
                        BoxConstraints(minWidth: iconSize + 4, minHeight: iconSize),
                    padding: EdgeInsets.zero,
                    onPressed: () => context
                        .read<CartProvider>()
                        .decrementQuantity(item.product.id),
                  ),
                ],
              ),
            ),

            // Delete
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red[300], size: iconSize),
              constraints:
                  BoxConstraints(minWidth: iconSize + 4, minHeight: iconSize + 4),
              padding: EdgeInsets.zero,
              onPressed: () =>
                  context.read<CartProvider>().removeItem(item.product.id),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartTotalSection extends StatelessWidget {
  final CartProvider cart;
  const _CartTotalSection({required this.cart});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final labelFont = screenWidth < 360 ? 13.0 : (screenWidth < 600 ? 15.0 : 17.0);
    final totalFont = screenWidth < 360 ? 18.0 : (screenWidth < 600 ? 22.0 : 26.0);
    final btnFont = screenWidth < 360 ? 14.0 : (screenWidth < 600 ? 16.0 : 18.0);
    final btnHeight = screenWidth < 360 ? 44.0 : (screenWidth < 600 ? 52.0 : 58.0);

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05, vertical: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Items', style: TextStyle(fontSize: labelFont, color: Colors.grey[600])),
              Text('${cart.itemCount}',
                  style: TextStyle(fontSize: labelFont, fontWeight: FontWeight.w600)),
            ],
          ),
          SizedBox(height: screenHeight * 0.008),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total',
                  style: TextStyle(
                      fontSize: totalFont,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1A2E))),
              Text('\$${cart.totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontSize: totalFont,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF6C63FF))),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
          SizedBox(
            width: double.infinity,
            height: btnHeight,
            child: ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    contentPadding: EdgeInsets.all(screenWidth * 0.06),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(screenWidth * 0.04),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.check_circle,
                              size: screenWidth * 0.1,
                              color: const Color(0xFF6C63FF)),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        const Text('Order Placed!',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 20)),
                        SizedBox(height: screenHeight * 0.01),
                        Text(
                          'Total: \$${cart.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 15),
                        ),
                      ],
                    ),
                    actions: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            cart.clearCart();
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                                vertical: screenHeight * 0.015),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('OK',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, size: 18),
                  SizedBox(width: screenWidth * 0.02),
                  Text('Checkout',
                      style: TextStyle(
                          fontSize: btnFont, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}