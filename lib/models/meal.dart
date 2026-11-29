class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
    this.youtubeUrl = '',
  });

  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String youtubeUrl;

  /// Reads one meal from the TheMealDB API.
  factory Meal.fromApi(Map<String, dynamic> json) {
    final ingredients = <String>[];

    // The API sends up to 20 numbered ingredient fields.
    for (var i = 1; i <= 20; i++) {
      final item = (json['strIngredient$i'] ?? '').toString().trim();
      final measure = (json['strMeasure$i'] ?? '').toString().trim();
      if (item.isNotEmpty) {
        ingredients.add('$measure $item'.trim());
      }
    }

    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? 'Unknown meal').toString(),
      thumbnail: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      ingredients: ingredients,
      youtubeUrl: (json['strYoutube'] ?? '').toString().trim(),
    );
  }

  /// Reads one meal that was saved on the phone.
  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] as String,
      name: json['name'] as String,
      thumbnail: json['thumbnail'] as String,
      category: json['category'] as String? ?? '',
      area: json['area'] as String? ?? '',
      instructions: json['instructions'] as String? ?? '',
      ingredients: List<String>.from(json['ingredients'] as List? ?? []),
      youtubeUrl: json['youtubeUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
      'category': category,
      'area': area,
      'instructions': instructions,
      'ingredients': ingredients,
      'youtubeUrl': youtubeUrl,
    };
  }
}