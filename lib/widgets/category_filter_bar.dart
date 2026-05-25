import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';

class CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  const CategoryFilterBar({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final categoryProvider = context.watch<CategoryProvider>();

    final chipFont = screenWidth < 360 ? 10.0 : (screenWidth < 600 ? 12.0 : 13.0);
    final hPad = screenWidth * 0.03;
    final chipHPad = screenWidth * 0.03;
    final chipVPad = screenHeight * 0.008;

    final allCategories = ['All', ...categories];

    return Container(
      height: screenHeight * 0.055,
      margin: EdgeInsets.only(top: screenHeight * 0.01),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: hPad),
        itemCount: allCategories.length,
        separatorBuilder: (_, _) => SizedBox(width: screenWidth * 0.02),
        itemBuilder: (context, index) {
          final cat = allCategories[index];
          final selected = categoryProvider.isSelected(cat);

          String displayName = cat;
          if (cat != 'All') {
            displayName = cat
                .split(' ')
                .map((w) => w[0].toUpperCase() + w.substring(1))
                .join(' ');
          }

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: FilterChip(
              label: Text(displayName),
              selected: selected,
              onSelected: (_) => categoryProvider.setCategory(cat),
              labelStyle: TextStyle(
                color: selected ? Colors.white : const Color(0xFF444444),
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                fontSize: chipFont,
              ),
              backgroundColor: const Color(0xFFF0F0F5),
              selectedColor: const Color(0xFF6C63FF),
              side: BorderSide(
                color: selected ? const Color(0xFF6C63FF) : Colors.transparent,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.symmetric(horizontal: chipHPad, vertical: chipVPad),
              showCheckmark: false,
              elevation: selected ? 2 : 0,
              shadowColor: const Color(0xFF6C63FF).withValues(alpha: 0.3),
            ),
          );
        },
      ),
    );
  }
}