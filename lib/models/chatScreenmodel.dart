import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String? text;
  final String? imageUrl;
  final Timestamp timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    this.text,
    this.imageUrl,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'senderId': senderId,
        'text': text,
        'imageUrl': imageUrl,
        'timestamp': timestamp,
      };

  factory ChatMessage.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      senderId: data['senderId'] as String,
      text: data['text'] as String?,
      imageUrl: data['imageUrl'] as String?,
      timestamp: (data['timestamp'] as Timestamp?) ?? Timestamp.now(),
    );
  }
}
