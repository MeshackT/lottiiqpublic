abstract class RandomPredictionState {}

class RandomPredictionInitial extends RandomPredictionState {}

class RandomPredictionLoading extends RandomPredictionState {}

class RandomPredictionGenerated extends RandomPredictionState {
  final List<int> predictedNumbers;
  RandomPredictionGenerated(this.predictedNumbers);
}

class RandomPredictionError extends RandomPredictionState {
  final String message;
  RandomPredictionError(this.message);
}
