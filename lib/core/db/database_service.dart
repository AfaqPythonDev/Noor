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
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, 'noor.db');

    final dbFile = File(dbPath);
    bool exists = await dbFile.exists();

    if (exists) {
      try {
        ByteData data = await rootBundle.load('assets/db/noor.db');
        int assetSize = data.lengthInBytes;
        int diskSize = await dbFile.length();
        if (assetSize != diskSize) {
          exists = false; // Force re-copy asset if byte size changed
        }
      } catch (e) {
        // Ignore asset load error if running in isolated unit test
      }
    }

    if (!exists) {
      await _copyAssetDb(dbPath);
    }

    Database db;
    try {
      db = await openDatabase(dbPath, readOnly: true);
    } catch (e) {
      db = await openDatabase(dbPath);
    }

    // Verify required tables and content exist
    bool valid = await _verifyDatabaseIntegrity(db);
    if (!valid) {
      await db.close();
      await _copyAssetDb(dbPath);
      try {
        db = await openDatabase(dbPath, readOnly: true);
      } catch (e) {
        db = await openDatabase(dbPath);
      }
    }

    return db;
  }

  Future<void> _copyAssetDb(String dbPath) async {
    try {
      await Directory(dirname(dbPath)).create(recursive: true);
      ByteData data = await rootBundle.load('assets/db/noor.db.gz');
      List<int> compressedBytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      List<int> decompressedBytes = gzip.decode(compressedBytes);
      await File(dbPath).writeAsBytes(decompressedBytes, flush: true);
    } catch (e) {
      print('Error copying DB asset: $e');
    }
  }

  Future<bool> _verifyDatabaseIntegrity(Database db) async {
    try {
      final tafseerCount = Sqflite.firstIntValue(await db.rawQuery("SELECT COUNT(*) FROM tafseer"));
      final hadithTransCount = Sqflite.firstIntValue(await db.rawQuery("SELECT COUNT(*) FROM hadith_translations"));
      final sharhCount = Sqflite.firstIntValue(await db.rawQuery("SELECT COUNT(*) FROM sharh"));

      final sampleHadith = await db.rawQuery("SELECT text_ar FROM hadiths LIMIT 1");
      if (sampleHadith.isNotEmpty) {
        String text = sampleHadith.first['text_ar'] as String;
        if (text.contains('الحديث رقم') || text.contains('آية 1 من سورة')) {
          return false; // Old placeholder DB found on disk -> force copy new DB asset
        }
      }

      if ((tafseerCount ?? 0) == 0 || (hadithTransCount ?? 0) == 0 || (sharhCount ?? 0) == 0) {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}

