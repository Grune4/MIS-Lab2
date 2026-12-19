class MealDetail {
  String id;
  String name;
  String category;
  String area;
  String instructions;
  String thumbnail;
  String youtubeUrl;
  List<String> ingredients;

  MealDetail ({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.youtubeUrl,
    required this.ingredients
  });

  factory MealDetail.fromJson (Map<String, dynamic> data) {
    List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = data['strIngredient$i']?.toString().trim();
      final measure = data['strMeasure$i']?.toString().trim();

      if (ingredient != null && ingredient.isNotEmpty) {
        final formatted = (measure != null && measure.isNotEmpty) ? '$measure $ingredient' : ingredient;
        ingredients.add(formatted);
      }
    }

    return MealDetail (
      id : data['idMeal'] ?? '',
      name : data['strMeal'] ?? '',
      category : data['strCategory'] ?? '',
      area : data['strArea'] ?? '',
      instructions : data['strInstructions'] ?? '',
      thumbnail : data['strMealThumb'] ?? '',
      youtubeUrl : data['strYoutube'] ?? '',
      ingredients : ingredients
    );
  }
}