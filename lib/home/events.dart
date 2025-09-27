// events.dart
abstract class LottoEvent {}

// load last saved data
class LoadLastSavedNumbersEvent extends LottoEvent {
  final String lottoType;
  LoadLastSavedNumbersEvent(this.lottoType);
}

// save to firestore
class SaveSelectedNumbersEvent extends LottoEvent {
  final String lottoType;
  final List<int> numbersList;

  SaveSelectedNumbersEvent(this.lottoType, this.numbersList);
}

// load all data
class LoadLottoData extends LottoEvent {
  final String lottoType;
  LoadLottoData(this.lottoType);
}

// delete from firestore
class DeleteLottoEntryEvent extends LottoEvent {
  final String lottoType;
  final String documentId;

  DeleteLottoEntryEvent(this.lottoType, this.documentId);
}

// Check for duplicates
class CheckDuplicateNumbersEvent extends LottoEvent {
  final String lottoType;
  final List<int> numbersList;

  CheckDuplicateNumbersEvent(this.lottoType, this.numbersList);
}

class ForceSaveNumbersEvent extends LottoEvent {
  final String lottoType;
  final List<int> numbersList;

  ForceSaveNumbersEvent(this.lottoType, this.numbersList);
}
