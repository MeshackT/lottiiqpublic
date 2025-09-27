abstract class PredictionEvent {}

class GeneratePredictionEvent extends PredictionEvent {
  final String collectionName;
  final String countOption; // "All", "5", or "10"

  GeneratePredictionEvent(this.collectionName, this.countOption);
}

class GenerateHotColdPredictionEvent extends PredictionEvent {
  final String collectionName;
  final String countOption;

  GenerateHotColdPredictionEvent({
    required this.collectionName,
    this.countOption = "All",
  });
}
