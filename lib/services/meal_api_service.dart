import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // 🔍 Search meals
  Future<List<Meal>> searchMeals(String keyword) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/search.php?s=$keyword'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null) return [];
      return (data['meals'] as List).map((e) => Meal.fromJson(e)).toList();
    } else {
      throw Exception('Lỗi tìm kiếm');
    }
  }

  // 🎲 Random meal
  Future<Meal?> getRandomMeal() async {
    final response = await http.get(Uri.parse('$_baseUrl/random.php'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Meal.fromJson(data['meals'][0]);
    } else {
      throw Exception('Lỗi random meal');
    }
  }

  // 🎲 Multiple random meals
  Future<List<Meal>> getRandomMeals(int count) async {
    List<Meal> meals = [];

    for (int i = 0; i < count; i++) {
      final response = await http.get(Uri.parse('$_baseUrl/random.php'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        meals.add(Meal.fromJson(data['meals'][0]));
      }
    }

    return meals;
  }

  // 📋 Get all categories
  Future<List<String>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['categories'] == null) return [];
      return (data['categories'] as List)
          .map((e) => e['strCategory'] as String)
          .toList();
    } else {
      throw Exception('Lỗi load categories');
    }
  }

  // 🔍 Filter by category
  Future<List<Meal>> filterByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/filter.php?c=$category'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['meals'] == null) return [];

      // Filter endpoint trả về data rút gọn, cần fetch detail cho mỗi meal
      List<Meal> meals = [];
      for (var item in (data['meals'] as List).take(12)) {
        final detailResponse = await http.get(
          Uri.parse('$_baseUrl/lookup.php?i=${item['idMeal']}'),
        );

        if (detailResponse.statusCode == 200) {
          final detailData = json.decode(detailResponse.body);
          if (detailData['meals'] != null) {
            meals.add(Meal.fromJson(detailData['meals'][0]));
          }
        }
      }

      return meals;
    } else {
      throw Exception('Lỗi filter category');
    }
  }
}
