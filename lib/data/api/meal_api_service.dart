import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:submission/data/api/model/meal.dart';
import 'package:submission/data/api/model/meals_response.dart';

class MealApiService {
  final String baseUrl = "https://www.themealdb.com/api/json/v1/1";

  Future<List<Meal>> searchMeal(String query) async {
    final url = Uri.parse(
      "$baseUrl/search.php?s=${Uri.encodeComponent(query)}",
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = MealsResponse.fromJson(json.decode(response.body));
      return data.meals;
    } else {
      throw Exception("Gagal memuat data makanan");
    }
  }
}
