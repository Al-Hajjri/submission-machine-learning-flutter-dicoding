import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:submission/service/gemini_service.dart';
import 'package:submission/service/image_clasification_service.dart';
import 'package:submission/static/result_clasification_state.dart';

class ResultClassificationProvider extends ChangeNotifier {
  final ImageClassificationService _service;
  final GeminiService _geminiService = GeminiService();

  ResultClassificationProvider(this._service);

  ResultClassificationState _state = ResultClassificationInitial();
  ResultClassificationState get state => _state;

  Future<void> classifyImage(String imagePath) async {
    _state = ResultClassificationLoading();
    notifyListeners();

    try {
      final classifications = await _service.inferenceFrame(imagePath);

      if (classifications.isEmpty) {
        _state = ResultClassificationError("Tidak ada hasil klasifikasi.");
      } else {
        final sorted = Map.fromEntries(
          classifications.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value)),
        );

        _state = ResultClassificationSuccess(classifications: sorted);
      }
    } catch (e) {
      _state = ResultClassificationError(_handleError(e));
    }

    notifyListeners();
  }

  Future<void> fetchNutrition(String foodName) async {
    final currentState = _state;

    if (currentState is! ResultClassificationSuccess) return;

    _state = ResultClassificationLoadingNutrition(currentState.classifications);
    notifyListeners();

    try {
      final data = await _geminiService.getNutrition(foodName);

      _state = ResultClassificationSuccess(
        classifications: currentState.classifications,
        nutrition: data,
      );
    } catch (e) {
      _state = ResultClassificationError(_handleError(e));
    }

    notifyListeners();
  }

  String _handleError(Object e) {
    if (e is SocketException) {
      return "Tidak ada koneksi internet.";
    } else if (e is TimeoutException) {
      return "Request terlalu lama. Silakan coba lagi nanti.";
    } else {
      return "Gagal memuat data makanan.";
    }
  }

  void reset() {
    _state = ResultClassificationInitial();
    notifyListeners();
  }
}
