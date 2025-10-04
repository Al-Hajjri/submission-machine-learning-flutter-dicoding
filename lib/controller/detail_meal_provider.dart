import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:submission/data/api/meal_api_service.dart';
import 'package:submission/static/detail_meal_state.dart';

class DetailMealProvider extends ChangeNotifier {
  final MealApiService mealService;

  DetailMealProvider(this.mealService);

  DetailMealState _state = DetailNoneState();
  DetailMealState get state => _state;

  Future<void> fetchMeals(String query) async {
    _state = DetailLoadingState();
    notifyListeners();

    try {
      final meals = await mealService.searchMeal(query);

      if (meals.isEmpty) {
        _state = DetailErrorState("Data makanan tidak ditemukan.");
      } else {
        _state = DetailLoadedState(meals.first);
      }
    } catch (e) {
      String errorMessage = "Terjadi kesalahan";
      if (e is SocketException) {
        errorMessage = "Tidak ada koneksi internet.";
      } else if (e is TimeoutException) {
        errorMessage = "Request terlalu lama. Silakan coba lagi nanti.";
      } else {
        errorMessage = "Gagal memuat data makanan.";
      }
      _state = DetailErrorState(errorMessage);
    }
    notifyListeners();
  }

  void clearMeals() {
    _state = DetailNoneState();
    notifyListeners();
  }
}
