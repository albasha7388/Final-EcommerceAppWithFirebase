import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF6C63FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag, size: screenWidth * 0.2, color: Colors.white),
            SizedBox(height: screenHeight * 0.03),
            Text('ShopEase', style: TextStyle(
              fontSize: screenWidth < 360 ? 28.0 : 36.0,
              fontWeight: FontWeight.w800, color: Colors.white)),
            SizedBox(height: screenHeight * 0.01),
            Text('Your favorite shopping app',
              style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
            SizedBox(height: screenHeight * 0.06),
            const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
          ],
        ),
      ),
    );
  }
}