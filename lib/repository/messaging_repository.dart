import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lottoiq/model/messaging_model.dart';

class MessageRepository {
  final FirebaseFirestore _firestore;
  final String currentUserId;

  MessageRepository({FirebaseFirestore? firestore, required this.currentUserId})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // Returns a stream of chat messages ordered by timestamp ascending
  Stream<List<ChatMessage>> messagesStream() {
    return _firestore
        .collection('messages')
        .orderBy('timeStamp', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatMessage.fromFirestore(doc, currentUserId))
              .toList(),
        );
  }

  // Sends a message to Firestore
  Future<void> sendMessage(String message, String userName) async {
    try {
      final docRef = _firestore.collection('messages').doc();
      await docRef.set({
        'message': message,
        'userId': currentUserId,
        'userName': userName,
        'timeStamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // You can log or rethrow the error
      throw Exception('Error sending message: $e');
    }
  }

  Future<void> toggleLike(String messageId, String currentUserId) async {
    final docRef = _firestore.collection('messages').doc(messageId);

    final docSnapshot = await docRef.get();
    if (!docSnapshot.exists) return;

    final data = docSnapshot.data()!;
    final likedBy = List<String>.from(data['likedBy'] ?? []);

    if (likedBy.contains(currentUserId)) {
      likedBy.remove(currentUserId);
    } else {
      likedBy.add(currentUserId);
    }

    await docRef.update({'likedBy': likedBy});
  }

  Future<void> deleteMessage(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).delete();
    } catch (e) {
      throw Exception("Error deleting message: $e");
    }
  }
}
