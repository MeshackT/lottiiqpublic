// models/prediction_model.dart
class PredictionModel {
  final List<int> selectedNumbers;

  PredictionModel({required this.selectedNumbers});

  factory PredictionModel.fromMap(Map<String, dynamic> data) {
    return PredictionModel(
      selectedNumbers: List<int>.from(data['selectedNumbers'] ?? []),
    );
  }
}
