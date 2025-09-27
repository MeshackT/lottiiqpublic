class LottoEntry {
  final String id;
  final List<int> numbers;
  final String userId;

  LottoEntry({required this.id, required this.numbers, required this.userId});

  factory LottoEntry.fromFirestore(String id, Map<String, dynamic> data) {
    return LottoEntry(
      id: id,
      numbers: List<int>.from(data['selectedNumbers'] ?? []),
      userId: data['userId'] ?? '',
    );
  }
}
