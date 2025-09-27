import 'package:lottoiq/model/lotto_Model.dart';

abstract class LottoState {}

// save to firestore process
class LottoInitial extends LottoState {}

class LottoSaving extends LottoState {}

class LottoSaved extends LottoState {}

// view data by loading process
class LottoLoading extends LottoState {}

class LottoLoaded extends LottoState {
  final List<LottoEntry> entries;
  LottoLoaded(this.entries);
}

class LottoEmpty extends LottoState {}

// error fetching
class LottoError extends LottoState {
  final String error;
  LottoError(this.error);
}

// saved to firestore
class LastSavedNumbersLoaded extends LottoState {
  final List<int> lastSavedNumbers;
  LastSavedNumbersLoaded(this.lastSavedNumbers);
}

// Check for duplicates
class LottoDuplicateFound extends LottoState {}

class LottoNoDuplicateFound extends LottoState {}
