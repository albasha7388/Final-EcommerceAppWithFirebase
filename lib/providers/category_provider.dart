import 'package:flutter/material.dart';

class CategoryProvider extends ChangeNotifier {
  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  void setCategory(String category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  void resetCategory() {
    _selectedCategory = 'All';
    notifyListeners();
  }

  bool isSelected(String category) => _selectedCategory == category;
}