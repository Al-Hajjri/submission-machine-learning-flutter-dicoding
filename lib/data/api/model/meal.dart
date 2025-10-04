class Meal {
  final String idMeal;
  final String strMeal;
  final String? strInstructions;
  final String? strMealThumb;
  final List<String> ingredients;
  final List<String> measures;

  Meal({
    required this.idMeal,
    required this.strMeal,
    this.strInstructions,
    this.strMealThumb,
    required this.ingredients,
    required this.measures,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> ingredients = [];
    List<String> measures = [];

    for (int i = 1; i <= 20; i++) {
      final ing = json["strIngredient$i"];
      final meas = json["strMeasure$i"];

      if (ing != null && ing.toString().trim().isNotEmpty) {
        ingredients.add(ing.toString().trim());
        measures.add(meas?.toString().trim() ?? "");
      }
    }

    return Meal(
      idMeal: json["idMeal"],
      strMeal: json["strMeal"],
      strInstructions: json["strInstructions"],
      strMealThumb: json["strMealThumb"],
      ingredients: ingredients,
      measures: measures,
    );
  }
}
