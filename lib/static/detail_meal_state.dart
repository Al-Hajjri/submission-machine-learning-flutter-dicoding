import 'package:submission/data/api/model/meal.dart';

sealed class DetailMealState {}

class DetailNoneState extends DetailMealState {}

class DetailLoadingState extends DetailMealState {}

class DetailErrorState extends DetailMealState {
  final String error;
  DetailErrorState(this.error);
}

class DetailLoadedState extends DetailMealState {
  final Meal detail;
  DetailLoadedState(this.detail);
}
