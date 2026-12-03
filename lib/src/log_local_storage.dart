import 'dart:convert';

import 'package:sqflite/sqflite.dart' as sqflite;

import 'config.dart';
import 'log_model.dart';
import 'storage_driver.dart';

class LogLocalStorage extends StorageDriver {
  static String table = "logs";
  static sqflite.Database? _database;

  static Future<sqflite.Database> _initUserDatabase() async {
    final databasePath = await sqflite.getDatabasesPath();
    String userDatabasePath = "$databasePath/$DATABASE_NAME.db";

    return await sqflite.openDatabase(
      userDatabasePath,
      version: DATABASE_VERSION,
      onCreate: (sqflite.Database db, int version) async {
        await db.execute('''
        CREATE TABLE IF NOT EXISTS $TABLE_NAME (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          data TEXT
        );
        ''');
      },
    );
  }

  @override
  Future<List<LogModel>> getLogs() async {
    final db = await database;

    final result = await db.query(table, orderBy: 'id DESC');

    var list = <LogModel>[];

    for (var item in result) {
      list.add(LogModel.fromJson(item["data"] as String));
    }

    return list;
  }

  static Future<sqflite.Database> get database async {
    _database ??= await _initUserDatabase();
    return _database!;
  }

  Future<void> truncate() async {
    final db = await database;

    await db.execute("DELETE FROM $table;");
  }

  @override
  Future<bool> store(LogModel log) async {
    final db = await database;

    int id = await db.insert(table, {
      "data": jsonEncode(log.toMap()),
    });

    return id > 0;
  }

  @override
  Future<bool> storeLogs(List<LogModel> logs) async {
    try {
      final db = await database;
      await db.transaction((txn) async {
        for (var log in logs) {
          await txn.insert(table, {"data": log.toJson()});
        }
      });

      return true;
    } catch (e) {
      return false;
    }
  }
}
