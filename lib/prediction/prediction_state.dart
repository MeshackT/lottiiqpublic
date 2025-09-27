abstract class PredictionState {}

class PredictionInitial extends PredictionState {}

class PredictionLoading extends PredictionState {}

class PredictionGenerated extends PredictionState {
  final List<int> predictedNumbers;

  PredictionGenerated(this.predictedNumbers);
}

class PredictionError extends PredictionState {
  final String message;

  PredictionError(this.message);
}

//cold and warm numbers
// prediction_state.dart
class PredictionHotColdGenerated extends PredictionState {
  final Map<String, List<int>> hotColdNumbers;

  PredictionHotColdGenerated(this.hotColdNumbers);
}
