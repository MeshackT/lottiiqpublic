import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'random_prediction_event.dart';
import 'random_prediction_state.dart';

class RandomPredictionBloc
    extends Bloc<RandomPredictionEvent, RandomPredictionState> {
  RandomPredictionBloc() : super(RandomPredictionInitial()) {
    on<GenerateRandomPrediction>((event, emit) async {
      emit(RandomPredictionLoading());

      try {
        final rand = Random();
        List<int> result;

        if (event.lottoType == 'lotto') {
          // 6 unique numbers from 1 to 52
          result = _generateUniqueNumbers(rand, 6, 52);
        } else if (event.lottoType == 'jackpot') {
          // 4 unique numbers from 1 to 36 + 1 special number from 1 to 20
          final mainNumbers = _generateUniqueNumbers(rand, 4, 36);
          final lastNumber = rand.nextInt(20) + 1;
          result = [...mainNumbers, lastNumber];
        } else {
          // daily lotto: 5 unique numbers from 1 to 36
          result = _generateUniqueNumbers(rand, 5, 36);
        }

        result.sort();

        emit(RandomPredictionGenerated(result));
      } catch (e) {
        emit(RandomPredictionError('Failed to generate prediction: $e'));
      }
    });
  }

  List<int> _generateUniqueNumbers(Random rand, int count, int max) {
    final Set<int> numbers = {};
    while (numbers.length < count) {
      numbers.add(rand.nextInt(max) + 1);
    }
    return numbers.toList();
  }
}
