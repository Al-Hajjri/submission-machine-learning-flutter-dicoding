sealed class ResultClassificationState {}

class ResultClassificationInitial extends ResultClassificationState {}

class ResultClassificationLoading extends ResultClassificationState {}

class ResultClassificationSuccess extends ResultClassificationState {
  final Map<String, double> classifications;
  final Map<String, dynamic>? nutrition;

  ResultClassificationSuccess({required this.classifications, this.nutrition});
}

class ResultClassificationLoadingNutrition extends ResultClassificationState {
  final Map<String, double> classifications;

  ResultClassificationLoadingNutrition(this.classifications);
}

class ResultClassificationError extends ResultClassificationState {
  final String message;

  ResultClassificationError(this.message);
}
