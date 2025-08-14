import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crm_app/models/chatScreenmodel.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  /// Deterministic chat id for two users
  String chatIdFor(String a, String b) {
    final list = [a, b]..sort();
    return '${list[0]}_${list[1]}';
  }

  /// messages collection reference
  CollectionReference<Map<String, dynamic>> _msgs(String chatId) =>
      _db.collection('chats').doc(chatId).collection('messages');

  /// Ensure chat doc exists with participants array (useful for rules/queries)
  Future<void> ensureChatDoc(String currentUserId, String otherUserId) async {
    String chatId = chatIdFor(currentUserId, otherUserId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentReference chatDocRef =
          FirebaseFirestore.instance.collection('chats').doc(chatId);

      DocumentSnapshot chatDoc = await transaction.get(chatDocRef);

      if (!chatDoc.exists) {
        transaction.set(chatDocRef, {
          'participants': [currentUserId, otherUserId],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Future<void> sendText({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    final msgRef = _msgs(chatId).doc();
    await _db.runTransaction((txn) async {
      txn.set(msgRef, {
        'senderId': senderId,
        'text': text,
        'imageUrl': null,
        'timestamp': FieldValue.serverTimestamp(),
      });
      txn.update(_db.collection('chats').doc(chatId), {
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<String> _uploadImageBytes({
    required Uint8List bytes,
    required String chatId,
    required String senderId,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$senderId.jpg';
    final ref = _storage.ref().child('chat_images/$chatId/$fileName');
    final task = await ref.putData(bytes);
    return await task.ref.getDownloadURL();
  }

  /// Pick an image and send as a message
  Future<void> pickAndSendImage({
    required String chatId,
    required String senderId,
    ImageSource source = ImageSource.gallery,
  }) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final url = await _uploadImageBytes(
      bytes: bytes,
      chatId: chatId,
      senderId: senderId,
    );
    final msgRef = _msgs(chatId).doc();
    await _db.runTransaction((txn) async {
      txn.set(msgRef, {
        'senderId': senderId,
        'text': null,
        'imageUrl': url,
        'timestamp': FieldValue.serverTimestamp(),
      });
      txn.update(_db.collection('chats').doc(chatId), {
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Real-time stream ordered by timestamp
  Stream<List<ChatMessage>> messagesStream(String chatId) {
    return _msgs(chatId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());
  }
}
