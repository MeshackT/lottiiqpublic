import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';
import 'package:lottoiq/model/lotto_Model.dart';

class LottoRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Logger logger = Logger(printer: PrettyPrinter(colors: true));

  LottoRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  // Save numbers to firestore
  Future<void> saveSelectedNumbers({
    required String lottoType,
    required List<int> numbersList,
  }) async {
    final collectionName = _collectionNameFromType(lottoType);
    final userId = _auth.currentUser?.uid ?? 'unknown_user';

    final docRef = _firestore.collection(collectionName).doc();

    await docRef.set({
      'selectedNumbers': numbersList, // Consistent key
      'userId': userId,
      'documentId': docRef.id,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Check for duplicates

  Future<bool> checkDuplicateNumbers({
    required String lottoType,
    required List<int> numbersList,
  }) async {
    final collectionName = _collectionNameFromType(lottoType);
    final userId = _auth.currentUser?.uid ?? 'unknown_user';

    final querySnapshot = await _firestore
        .collection(collectionName)
        .where('userId', isEqualTo: userId)
        .get();

    final sortedInput = List.from(numbersList)..sort();

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final storedNumbers = (data['selectedNumbers'] as List<dynamic>)
          .cast<int>();

      final sortedStored = List.from(storedNumbers)..sort();

      if (const ListEquality().equals(sortedInput, sortedStored)) {
        return true;
      }
    }

    return false;
  }

  // Get last saved numbers for a lotto type
  Future<List<int>?> getLastSavedNumbers(String lottoType) async {
    final collectionName = _collectionNameFromType(lottoType);

    final querySnapshot = await _firestore
        .collection(collectionName)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final data = querySnapshot.docs.first.data();
      final numbers = data['selectedNumbers'];
      if (numbers is List<dynamic>) {
        return numbers.cast<int>();
      }
    }
    return null;
  }

  // Get all lotto entries by type for current user
  Future<List<LottoEntry>> fetchEntriesByType(String type) async {
    final collectionName = _collectionNameFromType(type);
    final userId = _auth.currentUser?.uid ?? 'unknown_user';

    logger.i("This is the selected input: $type");

    final querySnapshot = await _firestore
        .collection(collectionName)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();
    if (querySnapshot.docs.isEmpty) {
      logger.w(
        "Collection '$collectionName' does not exist or has no documents.",
      );
      return [];
    }

    return querySnapshot.docs.map((doc) {
      // Inject userId manually since your Firestore data may not have it
      final data = doc.data();
      data['userId'] = userId;

      return LottoEntry.fromFirestore(doc.id, data);
    }).toList();
  }

  // Delete a lotto entry
  Future<void> deleteLottoEntry(String lottoType, String documentId) async {
    final collectionName = _collectionNameFromType(lottoType);
    await _firestore.collection(collectionName).doc(documentId).delete();
  }

  String _collectionNameFromType(String type) {
    switch (type.toLowerCase()) {
      case 'daily lotto':
        return 'dailylotto';
      case 'lotto':
        return 'lotto';
      case 'jackpot':
        return 'jackpot';
      default:
        throw Exception('Invalid lotto type: $type');
    }
  }
}
