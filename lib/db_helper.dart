import 'dart:async';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io';

import 'chat_message_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "chat.db");

    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE messages (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          text TEXT,
          isUser INTEGER,
          time TEXT
        )
      ''');
    });
  }

  Future<void> insertMessage(ChatMessage message) async {
    final db = await database;
    await db.insert('messages', {
      'text': message.text,
      'isUser': message.isUser ? 1 : 0,
      'time': message.time.toIso8601String(),
    });
  }

  Future<List<ChatMessage>> getMessages() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
    await db.query('messages', orderBy: 'id ASC');

    return List.generate(maps.length, (i) {
      return ChatMessage(
        text: maps[i]['text'],
        isUser: maps[i]['isUser'] == 1,
        time: DateTime.parse(maps[i]['time']),
      );
    });
  }

  Future<void> deleteAll() async {
    final db = await database;
    await db.delete('messages');
  }
}
