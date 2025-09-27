import 'package:cloud_firestore/cloud_firestore.dart';

class PredictionRepository {
  final FirebaseFirestore firestore;

  PredictionRepository({required this.firestore});

  Future<Map<String, List<int>>> fetchHotAndColdNumbers(
    String collectionName, {
    String countOption = "All",
  }) async {
    Query query = firestore.collection(collectionName);

    // Order by timestamp descending (most recent first)
    query = query.orderBy('timestamp', descending: true);

    // Apply count limit if set
    if (countOption == "5") {
      query = query.limit(5);
    } else if (countOption == "10") {
      query = query.limit(10);
    }
    // "All" means no limit

    final snapshot = await query.get();
    if (snapshot.docs.isEmpty) return {"hot": [], "cold": []};

    List<int> allNumbers = [];
    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final numbers =
          (data['selectedNumbers'] as List<dynamic>?)
              ?.whereType<int>()
              .toList() ??
          [];
      allNumbers.addAll(numbers);
    }

    Map<int, int> frequencyMap = {};
    for (int number in allNumbers) {
      frequencyMap[number] = (frequencyMap[number] ?? 0) + 1;
    }

    if (frequencyMap.isEmpty) return {"hot": [], "cold": []};

    // Sort numbers by frequency descending for hot, ascending for cold
    final sortedByFreqDesc = frequencyMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sortedByFreqAsc = List<MapEntry<int, int>>.from(
      sortedByFreqDesc.reversed,
    );

    // Return all numbers sorted as hot and cold lists
    final hotNumbers = sortedByFreqDesc.map((e) => e.key).toList();
    final coldNumbers = sortedByFreqAsc.map((e) => e.key).toList();

    return {"hot": hotNumbers, "cold": coldNumbers};
  }

  Future<List<int>> fetchPredictedNumbers(
    String collectionName, {
    String countOption = "All",
  }) async {
    Query query = firestore.collection(collectionName);

    // Order by timestamp to get recent documents
    query = query.orderBy('timestamp', descending: true);

    if (countOption == "5") {
      query = query.limit(5);
    } else if (countOption == "10") {
      query = query.limit(10);
    }
    // "All" → no limit applied

    final snapshot = await query.get();

    if (snapshot.docs.isEmpty) return [];

    List<int> allNumbers = [];

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final numbers =
          (data['selectedNumbers'] as List<dynamic>?)
              ?.whereType<int>()
              .toList() ??
          [];
      allNumbers.addAll(numbers);
    }

    Map<int, int> frequencyMap = {};
    for (int number in allNumbers) {
      frequencyMap[number] = (frequencyMap[number] ?? 0) + 1;
    }

    int numberCount = (collectionName == "lotto") ? 6 : 5;

    // Sort by frequency descending, take top numberCount
    final sortedNumbers = frequencyMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedNumbers.take(numberCount).map((entry) => entry.key).toList();
  }

  // Future<Map<String, List<int>>> fetchHotAndColdNumbers(
  //   String collectionName, {
  //   String countOption = "All",
  // }) async {
  //   Query query = firestore.collection(collectionName);
  //
  //   query = query.orderBy('timestamp', descending: true);
  //
  //   if (countOption == "5") {
  //     query = query.limit(5);
  //   } else if (countOption == "10") {
  //     query = query.limit(10);
  //   }
  //
  //   final snapshot = await query.get();
  //
  //   if (snapshot.docs.isEmpty) return {"hot": [], "cold": []};
  //
  //   List<int> allNumbers = [];
  //
  //   for (var doc in snapshot.docs) {
  //     final data = doc.data() as Map<String, dynamic>;
  //     final numbers =
  //         (data['selectedNumbers'] as List<dynamic>?)
  //             ?.whereType<int>()
  //             .toList() ??
  //         [];
  //     allNumbers.addAll(numbers);
  //   }
  //
  //   Map<int, int> frequencyMap = {};
  //   for (int number in allNumbers) {
  //     frequencyMap[number] = (frequencyMap[number] ?? 0) + 1;
  //   }
  //
  //   // Sort by frequency descending (hot numbers)
  //   final sortedDesc = frequencyMap.entries.toList()
  //     ..sort((a, b) => b.value.compareTo(a.value));
  //
  //   // Sort by frequency ascending (cold numbers)
  //   final sortedAsc = frequencyMap.entries.toList()
  //     ..sort((a, b) => a.value.compareTo(b.value));
  //
  //   // Extract keys and then sort by number ascending
  //   final hotNumbers = sortedDesc.map((e) => e.key).toList()..sort();
  //   final coldNumbers = sortedAsc.map((e) => e.key).toList()..sort();
  //
  //   return {"hot": hotNumbers, "cold": coldNumbers};
  // }
}
