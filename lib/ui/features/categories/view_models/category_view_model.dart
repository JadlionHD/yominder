import 'package:flutter/material.dart';
import '../../../../domain/models/category.dart';
import '../../../../data/repositories/category_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  final CategoryRepository _categoryRepository = CategoryRepository();
  
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();

    _categories = await _categoryRepository.getAll();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addCategory(String name, Color color) async {
    _errorMessage = null;
    
    if (_categories.any((c) => c.name.toLowerCase() == name.toLowerCase())) {
      _errorMessage = 'Category with this name already exists';
      notifyListeners();
      return false;
    }

    try {
      final category = Category(name: name, color: color, isDefault: false);
      await _categoryRepository.create(category);
      await loadCategories();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add category';
      notifyListeners();
      return false;
    }
  }

  Future<bool> isCategoryInUse(int id) async {
    return await _categoryRepository.isInUse(id);
  }

  Future<void> deleteCategory(int id) async {
    await _categoryRepository.delete(id);
    await loadCategories();
  }
}
