import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyStateWidget({super.key, required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final iconSize = screenWidth < 360 ? 60.0 : (screenWidth < 600 ? 80.0 : 100.0);
    final titleFont = screenWidth < 360 ? 14.0 : (screenWidth < 600 ? 18.0 : 22.0);
    final subFont = screenWidth < 360 ? 11.0 : (screenWidth < 600 ? 14.0 : 16.0);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.06),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: iconSize,
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.5)),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(title,
              style: TextStyle(fontSize: titleFont, fontWeight: FontWeight.w600,
                  color: const Color(0xFF333344)),
              textAlign: TextAlign.center),
            SizedBox(height: screenHeight * 0.01),
            Text(subtitle,
              style: TextStyle(fontSize: subFont, color: Colors.grey[500], height: 1.4),
              textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}