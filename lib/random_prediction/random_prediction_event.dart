abstract class RandomPredictionEvent {}

class GenerateRandomPrediction extends RandomPredictionEvent {
  final String lottoType;
  GenerateRandomPrediction(this.lottoType);
}
