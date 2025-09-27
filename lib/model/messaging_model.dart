import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String message;
  final String userId;
  final String userName;
  final DateTime timeStamp;
  final bool isSentByUser;
  final Set<String> likedBy;

  ChatMessage({
    required this.id,
    required this.message,
    required this.userId,
    required this.userName,
    required this.timeStamp,
    required this.isSentByUser,
    required this.likedBy,
  });

  factory ChatMessage.fromFirestore(
    DocumentSnapshot doc,
    String currentUserId,
  ) {
    final data = doc.data() as Map<String, dynamic>;

    final timestampField = data['timeStamp'] as Timestamp?;
    final timestamp = timestampField?.toDate() ?? DateTime.now();

    final likedByList = List<String>.from(data['likedBy'] ?? []);
    final likedBySet = likedByList.toSet();

    return ChatMessage(
      id: doc.id,
      message: data['message'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Unknown',
      timeStamp: timestamp,
      isSentByUser: data['userId'] == currentUserId,
      likedBy: likedBySet,
    );
  }
}
