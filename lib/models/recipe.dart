// Modelo que representa una receta de la API TheMealDB
class Recipe {
  final String id;
  final String name;
  final String image;
  final String category;
  final String ingredients;
  final String instructions;

  Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.category,
    required this.ingredients,
    required this.instructions,
  });

  // Constructor para crear una instancia desde JSON de la API
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      image: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      ingredients: json['strIngredient1'] ?? '',
      instructions: json['strInstructions'] ?? '',
    );
  }
}
