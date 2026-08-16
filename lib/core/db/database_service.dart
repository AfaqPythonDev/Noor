import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, 'noor.db');

    final exists = await File(dbPath).exists();

    if (!exists) {
      // Copy pre-built SQLite DB from assets
      try {
        await Directory(dirname(dbPath)).create(recursive: true);
        ByteData data = await rootBundle.load('assets/db/noor.db');
        List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await File(dbPath).writeAsBytes(bytes, flush: true);
      } catch (e) {
        // Fallback for desktop/testing if asset bundle isn't loaded
        print('Error copying DB asset: $e');
      }
    }

    try {
      return await openDatabase(dbPath, readOnly: true);
    } catch (e) {
      return await openDatabase(dbPath);
    }
  }
}

