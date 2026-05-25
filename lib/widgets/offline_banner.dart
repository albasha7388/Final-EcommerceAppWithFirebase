import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final font = screenWidth < 360 ? 10.0 : 12.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        border: Border(bottom: BorderSide(color: Colors.amber.shade300, width: 1)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 16, color: Colors.amber.shade800),
          SizedBox(width: screenWidth * 0.02),
          Expanded(
            child: Text('You are offline — showing cached data',
              style: TextStyle(color: Colors.amber.shade900, fontSize: font,
                  fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}