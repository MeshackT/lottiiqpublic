import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottoiq/prediction/prediction_event.dart';
import 'package:lottoiq/prediction/prediction_state.dart';
import 'package:lottoiq/repository/prediction_repository.dart';

class PredictionBloc extends Bloc<PredictionEvent, PredictionState> {
  final PredictionRepository predictionRepository;

  PredictionBloc({required this.predictionRepository})
    : super(PredictionInitial()) {
    on<GeneratePredictionEvent>(_onGeneratePrediction);
    on<GenerateHotColdPredictionEvent>(_onGenerateHotColdPrediction);
  }

  Future<void> _onGeneratePrediction(
    GeneratePredictionEvent event,
    Emitter<PredictionState> emit,
  ) async {
    emit(PredictionLoading());

    try {
      final predicted = await predictionRepository.fetchPredictedNumbers(
        event.collectionName,
        countOption: event.countOption,
      );
      emit(PredictionGenerated(predicted));
    } catch (e) {
      emit(PredictionError("Prediction failed: ${e.toString()}"));
    }
  }

  //   cold and warm numbers
  Future<void> _onGenerateHotColdPrediction(
    GenerateHotColdPredictionEvent event,
    Emitter<PredictionState> emit,
  ) async {
    emit(PredictionLoading());
    try {
      final result = await predictionRepository.fetchHotAndColdNumbers(
        event.collectionName,
        countOption: event.countOption,
      );
      emit(PredictionHotColdGenerated(result));
    } catch (e) {
      emit(PredictionError("Prediction failed: ${e.toString()}"));
    }
  }
}
