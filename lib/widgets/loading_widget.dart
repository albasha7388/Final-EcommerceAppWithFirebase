import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  const LoadingWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final msgFont = screenWidth < 360 ? 12.0 : 14.0;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: screenWidth * 0.12,
            height: screenWidth * 0.12,
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              color: Color(0xFF6C63FF),
            ),
          ),
          if (message != null) ...[
            SizedBox(height: screenHeight * 0.02),
            Text(message!, style: TextStyle(color: Colors.grey[600], fontSize: msgFont),
              textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}