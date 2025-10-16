import 'package:flutter/material.dart';
import 'dart:math';

class ChatbotScreen extends StatefulWidget {
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];

  // Rule-based offline chatbot
  String _getReply(String userMessage) {
    final msg = userMessage.toLowerCase();
    final rnd = Random();

    if (msg.contains("hello") || msg.contains("hi")) {
      return ["Hello! 👋", "Hi there! How can I help you?"][rnd.nextInt(2)];
    } else if (msg.contains("bye")) {
      return ["Goodbye! 👋", "See you later!"][rnd.nextInt(2)];
    } else if (msg.contains("crop")) {
      return "I can suggest crops based on season ";
    } else if (msg.contains("price")) {
      return "Today's tomato price is around ₹40/kg ";
    } else if (msg.contains("thanks")) {
      return "You're welcome! 🙂";
    } else if (msg.contains("complaint") ||
        msg.contains("bad") ||
        msg.contains("not good")) {
      return "I'm sorry to hear that 😔. Could you please provide your Gmail ID so our team can contact you?";
    } else if (msg.contains("Gmail")) {
      return "Thanks! Now please provide your phone number for quicker contact.";
    } else if (msg.contains("phonenumber")) {
      return "Thank you for your feedback! Our team will contact you soon. 📩";
    }
    return "Sorry, I didn’t understand that. Try asking about crop, price, or say hello.";
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({"sender": "user", "text": text});
    });

    _controller.clear();

    Future.delayed(Duration(milliseconds: 500), () {
      final botReply = _getReply(text);
      setState(() {
        _messages.add({"sender": "bot", "text": botReply});
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("AI Chatbot "),
        backgroundColor: const Color.fromARGB(255, 69, 175, 73),
      ),
      backgroundColor: const Color.fromARGB(255, 231, 243, 224),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["sender"] == "user";

                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.all(8),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue[100] : Colors.green[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(msg["text"] ?? ""),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Type your message...",
                      border: OutlineInputBorder(),
                      fillColor: Colors.blue,
                    ),
                  ),
                ),
                IconButton(icon: Icon(Icons.send), onPressed: _sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
