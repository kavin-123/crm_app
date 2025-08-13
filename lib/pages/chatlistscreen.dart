import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatPage extends StatefulWidget {
  final String currentUserId;
  final String otherUserId;

  const ChatPage({
    super.key,
    required this.currentUserId,
    required this.otherUserId,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();

  final List<Map<String, dynamic>> messages = [
    {
      "senderId": "user1",
      "text": "Hey there!",
      "imageUrl": null,
      "timestamp": DateTime.now().subtract(const Duration(minutes: 2)),
    },
    {
      "senderId": "user2",
      "text": "Hello! How’s it going?",
      "imageUrl": null,
      "timestamp": DateTime.now().subtract(const Duration(minutes: 1)),
    },
  ];

  void sendMessage({String? text, String? imageUrl}) {
    if ((text == null || text.trim().isEmpty) && imageUrl == null) return;

    setState(() {
      messages.add({
        "senderId": widget.currentUserId,
        "text": text,
        "imageUrl": imageUrl,
        "timestamp": DateTime.now(),
      });
    });

    messageController.clear();
  }

  void pickImage() async {
    // TODO: Integrate Image Picker + Firebase Storage upload
    sendMessage(imageUrl: "https://via.placeholder.com/150"); // demo
  }

  Widget buildMessage(Map<String, dynamic> msg) {
    bool isMe = msg["senderId"] == widget.currentUserId;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue[200] : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (msg["text"] != null && msg["text"].isNotEmpty)
              Text(
                msg["text"],
                style: const TextStyle(fontSize: 16),
              ),
            if (msg["imageUrl"] != null)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Image.network(
                  msg["imageUrl"],
                  width: 150,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              DateFormat('hh:mm a').format(msg["timestamp"]),
              style: const TextStyle(fontSize: 10, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: false,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return buildMessage(messages[index]);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.photo),
                  onPressed: pickImage,
                ),
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => sendMessage(text: messageController.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
