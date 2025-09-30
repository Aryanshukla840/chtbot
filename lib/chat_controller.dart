import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'chat_message_model.dart';
import 'db_helper.dart';

class ChatController extends GetxController {
  var messages = <ChatMessage>[].obs;
  var isTyping = false.obs;
  final DBHelper _dbHelper = DBHelper();

  @override
  void onInit() {
    super.onInit();
    loadMessages();
  }

  void loadMessages() async {
    final storedMessages = await _dbHelper.getMessages();
    messages.assignAll(storedMessages);
  }

  Future<void> sendMessage(String text) async {
    final userMsg = ChatMessage(text: text, isUser: true, time: DateTime.now());
    messages.add(userMsg);
    await _dbHelper.insertMessage(userMsg);
    isTyping.value = true;

    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=AIzaSyC1Zvt5a5Ztlc7JiGqbpxoKX_cIuNRJRCk');

    final body = jsonEncode({
      "contents": [
        {"parts": [{"text": text}]}
      ]
    });

    try {
      final response = await http.post(url,
          headers: {"Content-Type": "application/json"}, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final botText = data['candidates'][0]['content']['parts'][0]['text'];

        final botMsg = ChatMessage(text: botText, isUser: false, time: DateTime.now());
        messages.add(botMsg);
        await _dbHelper.insertMessage(botMsg);
      } else {
        final errMsg = ChatMessage(text: "Error: ${response.statusCode}", isUser: false, time: DateTime.now());
        messages.add(errMsg);
      }
    } catch (e) {
      final errMsg = ChatMessage(text: "Error: $e", isUser: false, time: DateTime.now());
      messages.add(errMsg);
    } finally {
      isTyping.value = false;
    }
  }

  Future<void> clearChat() async {
    await _dbHelper.deleteAll();
    messages.clear();
  }
}
