import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/meal.dart';

// Sử dụng ChangeNotifier để notify khi có thay đổi
class FavoriteData extends ChangeNotifier {
  final List<Meal> _favoriteMeals = [];
  static const String _storageKey =
      'favorite_meals'; // Key để lưu trong SharedPreferences

  List<Meal> get favoriteMeals => _favoriteMeals;

  // ← THÊM: Load dữ liệu từ SharedPreferences khi khởi động app
  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? favoritesJson = prefs.getString(_storageKey);

      if (favoritesJson != null) {
        final List<dynamic> decoded = json.decode(favoritesJson);
        _favoriteMeals.clear();

        // Chuyển từ JSON về Meal objects
        for (var item in decoded) {
          _favoriteMeals.add(Meal.fromJson(item));
        }

        notifyListeners();
        print('✅ Đã load ${_favoriteMeals.length} món yêu thích từ bộ nhớ');
      }
    } catch (e) {
      print('❌ Lỗi khi load favorites: $e');
    }
  }

  // ← THÊM: Lưu dữ liệu vào SharedPreferences
  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Chuyển List<Meal> thành JSON
      final List<Map<String, dynamic>> mealsJson = _favoriteMeals
          .map((meal) => meal.toJson())
          .toList();

      final String encoded = json.encode(mealsJson);
      await prefs.setString(_storageKey, encoded);

      print('💾 Đã lưu ${_favoriteMeals.length} món yêu thích');
    } catch (e) {
      print('❌ Lỗi khi lưu favorites: $e');
    }
  }

  bool isFavorite(String mealId) {
    return _favoriteMeals.any((m) => m.id == mealId);
  }

  void toggleFavorite(Meal meal) {
    if (_favoriteMeals.any((m) => m.id == meal.id)) {
      _favoriteMeals.removeWhere((m) => m.id == meal.id);
    } else {
      _favoriteMeals.add(meal);
    }
    notifyListeners();
    _saveFavorites(); // ← Lưu mỗi khi có thay đổi
  }

  void removeFavorite(String mealId) {
    _favoriteMeals.removeWhere((m) => m.id == mealId);
    notifyListeners();
    _saveFavorites(); // ← Lưu mỗi khi có thay đổi
  }

  // ← THÊM: Method để xóa tất cả (nếu cần)
  Future<void> clearAllFavorites() async {
    _favoriteMeals.clear();
    notifyListeners();
    await _saveFavorites();
  }
}

// Tạo instance global
final favoriteData = FavoriteData();
