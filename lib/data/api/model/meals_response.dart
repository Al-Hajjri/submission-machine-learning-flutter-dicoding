import 'dart:convert';

import 'package:submission/data/api/model/meal.dart';

MealsResponse mealsResponseFromJson(String str) =>
    MealsResponse.fromJson(json.decode(str));

class MealsResponse {
  final List<Meal> meals;

  MealsResponse({required this.meals});

  factory MealsResponse.fromJson(Map<String, dynamic> json) => MealsResponse(
    meals:
        json["meals"] == null
            ? []
            : List<Meal>.from(json["meals"].map((x) => Meal.fromJson(x))),
  );
}
