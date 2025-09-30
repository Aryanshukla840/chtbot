import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'chat_controller.dart';
import 'theme_controller.dart';

class SettingsPage extends StatelessWidget {
  SettingsPage({super.key, required bool isDark, required void Function(dynamic val) onThemeChanged});

  final ThemeController themeController = Get.find();
  final ChatController chatController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool isDark = themeController.isDark.value;

      return Scaffold(
        appBar: AppBar(
          title: const Text("Settings"),
          backgroundColor: isDark ? Colors.black : Colors.white,
          foregroundColor: isDark ? Colors.white : Colors.black,
        ),
        body: Container(
          color: isDark ? Colors.black : Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Theme",
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Dark Mode",
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontSize: 16),
                  ),
                  Switch(
                    value: isDark,
                    onChanged: (val) => themeController.toggleTheme(),
                    activeColor: Colors.white,
                    inactiveThumbColor: Colors.black,
                  ),
                ],
              ),

              const Divider(color: Colors.grey, height: 40),

              // Clear chat button
              Text(
                "Chat",
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: Icon(Icons.delete,
                    color: isDark ? Colors.white : Colors.black),
                title: Text("Clear Chat",
                    style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                onTap: () {
                  chatController.clearChat();
                  Get.snackbar(
                    "Chat Cleared",
                    "All messages have been deleted",
                    backgroundColor: isDark ? Colors.white12 : Colors.black12,
                    colorText: isDark ? Colors.white : Colors.black,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
              ),
            ],
          ),
        ),
      );
    });
  }
}
