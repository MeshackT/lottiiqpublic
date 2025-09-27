import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottoiq/home/events.dart';
import 'package:lottoiq/home/lotto_state.dart';
import 'package:lottoiq/repository/lotto_repository.dart';

class LottoBloc extends Bloc<LottoEvent, LottoState> {
  final LottoRepository repository;

  LottoBloc({required this.repository}) : super(LottoInitial()) {
    // Save to Firestore
    on<SaveSelectedNumbersEvent>(_onSaveSelectedNumbers);
    // Load last saved data
    on<LoadLastSavedNumbersEvent>(_onLoadLastSavedNumbers);
    // Load all data
    on<LoadLottoData>(_onLoadLottoData);
    // Delete from Firestore
    on<DeleteLottoEntryEvent>(_onDeleteLottoEntry);
    // Check for duplicate numbers
    on<CheckDuplicateNumbersEvent>(_onCheckDuplicateNumbersEvent);
    // Force save numbers even if duplicate
    on<ForceSaveNumbersEvent>(_onForceSaveNumbersEvent);
  }

  // 🔁 Check for duplicates
  Future<void> _onCheckDuplicateNumbersEvent(
    CheckDuplicateNumbersEvent event,
    Emitter<LottoState> emit,
  ) async {
    emit(LottoSaving());
    try {
      final isDuplicate = await repository.checkDuplicateNumbers(
        lottoType: event.lottoType,
        numbersList: event.numbersList,
      );

      if (isDuplicate) {
        emit(LottoDuplicateFound());
      } else {
        add(SaveSelectedNumbersEvent(event.lottoType, event.numbersList));
      }
    } catch (e) {
      emit(LottoError(e.toString()));
    }
  }

  // ✅ Force save even if duplicate
  Future<void> _onForceSaveNumbersEvent(
    ForceSaveNumbersEvent event,
    Emitter<LottoState> emit,
  ) async {
    emit(LottoSaving());
    try {
      await repository.saveSelectedNumbers(
        lottoType: event.lottoType,
        numbersList: event.numbersList,
      );
      emit(LottoSaved());
      add(LoadLastSavedNumbersEvent(event.lottoType));
    } catch (e) {
      emit(LottoError(e.toString()));
    }
  }

  // ✅ Save selected numbers
  Future<void> _onSaveSelectedNumbers(
    SaveSelectedNumbersEvent event,
    Emitter<LottoState> emit,
  ) async {
    emit(LottoSaving());
    try {
      await repository.saveSelectedNumbers(
        lottoType: event.lottoType,
        numbersList: event.numbersList,
      );
      emit(LottoSaved());
      add(LoadLastSavedNumbersEvent(event.lottoType));
    } catch (e) {
      emit(LottoError(e.toString()));
    }
  }

  // 🔁 Load last saved numbers
  Future<void> _onLoadLastSavedNumbers(
    LoadLastSavedNumbersEvent event,
    Emitter<LottoState> emit,
  ) async {
    try {
      final lastNumbers = await repository.getLastSavedNumbers(event.lottoType);
      emit(LastSavedNumbersLoaded(lastNumbers ?? []));
    } catch (e) {
      emit(LottoError(e.toString()));
    }
  }

  // 📦 Load all lotto entries
  Future<void> _onLoadLottoData(
    LoadLottoData event,
    Emitter<LottoState> emit,
  ) async {
    emit(LottoLoading());
    try {
      final entries = await repository.fetchEntriesByType(event.lottoType);
      if (entries.isEmpty) {
        emit(LottoEmpty());
      } else {
        emit(LottoLoaded(entries));
      }
    } catch (e) {
      emit(LottoError('Failed to fetch data'));
    }
  }

  // ❌ Delete lotto entry
  Future<void> _onDeleteLottoEntry(
    DeleteLottoEntryEvent event,
    Emitter<LottoState> emit,
  ) async {
    try {
      await repository.deleteLottoEntry(event.lottoType, event.documentId);
      add(LoadLottoData(event.lottoType)); // Reload after delete
    } catch (e) {
      emit(LottoError("Failed to delete entry"));
    }
  }
}
