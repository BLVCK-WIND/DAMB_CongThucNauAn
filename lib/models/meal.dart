class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final String youtube;
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.instructions,
    required this.youtube,
    required this.ingredients,
  });

  // ← Đọc từ JSON (API response)
  factory Meal.fromJson(Map<String, dynamic> json) {
    // Nếu data từ API (có strIngredient1, strIngredient2...)
    if (json.containsKey('strIngredient1')) {
      List<String> ingredients = [];

      for (int i = 1; i <= 20; i++) {
        final ingredient = json['strIngredient$i'];
        final measure = json['strMeasure$i'];

        if (ingredient != null && ingredient.toString().isNotEmpty) {
          ingredients.add('$ingredient - $measure');
        }
      }

      return Meal(
        id: json['idMeal'] ?? '',
        name: json['strMeal'] ?? '',
        thumbnail: json['strMealThumb'] ?? '',
        category: json['strCategory'] ?? '',
        area: json['strArea'] ?? '',
        instructions: json['strInstructions'] ?? '',
        youtube: json['strYoutube'] ?? '',
        ingredients: ingredients,
      );
    }
    // Nếu data từ SharedPreferences (format đơn giản)
    else {
      return Meal(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        thumbnail: json['thumbnail'] ?? '',
        category: json['category'] ?? '',
        area: json['area'] ?? '',
        instructions: json['instructions'] ?? '',
        youtube: json['youtube'] ?? '',
        ingredients: List<String>.from(json['ingredients'] ?? []),
      );
    }
  }

  // ← THÊM: Chuyển thành JSON để lưu vào SharedPreferences
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
      'category': category,
      'area': area,
      'instructions': instructions,
      'youtube': youtube,
      'ingredients': ingredients,
    };
  }

  // Thêm equality để so sánh meals
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Meal && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
