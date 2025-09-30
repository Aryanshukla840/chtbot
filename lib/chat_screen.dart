import 'package:chatgemini/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'chat_controller.dart';
import 'chat_message_model.dart';
import 'theme_controller.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatelessWidget {
  final ChatController chatController = Get.put(ChatController());
  final ThemeController themeController = Get.find();
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  ChatScreen({super.key});

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Widget _buildMessage(ChatMessage msg) {
    final time = DateFormat('hh:mm a').format(msg.time);
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: msg.isUser
              ? (themeController.isDark.value ? Colors.white24 : Colors.black12)
              : (themeController.isDark.value ? Colors.white10 : Colors.grey[200]),
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.white38, Colors.lightBlue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(2, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment:
          msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(msg.text,
                style: TextStyle(
                    color: themeController.isDark.value
                        ? Colors.white
                        : Colors.black87,
                    fontSize: 16)),
            const SizedBox(height: 4),
            Text(time,
                style: TextStyle(
                    color: themeController.isDark.value
                        ? Colors.white70
                        : Colors.black54,
                    fontSize: 10))
          ],
        ),
      ),
    );
  }

  Widget _buildQuickReplies() {
    final quickReplies = ["What is Flutter?", "Tell me a joke", "Explain AI"];
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: quickReplies.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor:
                themeController.isDark.value ? Colors.white12 : Colors.black12,
                foregroundColor:
                themeController.isDark.value ? Colors.white : Colors.black87,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () {
                chatController.sendMessage(quickReplies[index]);
              },
              child: Text(quickReplies[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor:
            themeController.isDark.value ? Colors.white24 : Colors.black12,
            child: Icon(Icons.smart_toy,
                size: 16,
                color: themeController.isDark.value ? Colors.white : Colors.black),
          ),
          const SizedBox(width: 8),
          Text("Bot is typing...",
              style: TextStyle(
                  color:
                  themeController.isDark.value ? Colors.white : Colors.black87)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      _scrollToBottom();
      return Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.lightBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )
              ),
            ),
            title: const Text(
              "Flutter AI Chat",
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.black87),
                onPressed: () {
                  Get.to(() => SettingsPage(
                    isDark: themeController.isDark.value,
                    onThemeChanged: (val) => themeController.toggleTheme(),
                  ));
                },
              )
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount:
                chatController.messages.length + (chatController.isTyping.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (chatController.isTyping.value &&
                      index == chatController.messages.length) {
                    return _buildTypingIndicator();
                  }
                  return _buildMessage(chatController.messages[index]);
                },
              ),
            ),
            _buildQuickReplies(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        filled: true,
                        fillColor: themeController.isDark.value
                            ? Colors.white12
                            : Colors.black12,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide(
                              color: themeController.isDark.value
                                  ? Colors.white24
                                  : Colors.black12
                          ),
                        )
                      ),
                      style: TextStyle(
                          color: themeController.isDark.value
                              ? Colors.white
                              : Colors.black87),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: themeController.isDark.value
                        ? Colors.lightBlue
                        : Colors.lightBlue,
                    child: IconButton(
                        icon: Icon(Icons.send,
                            color: Colors.white, size: 20),
                        onPressed: () {
                          if (textController.text.isNotEmpty) {
                            chatController.sendMessage(textController.text);
                            textController.clear();
                          }
                        }),
                  )
                ],
              ),
            )
          ],
        ),
      );
    });
  }
}
