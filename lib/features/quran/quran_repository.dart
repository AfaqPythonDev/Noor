import '../../core/db/database_service.dart';

class Surah {
  final int id;
  final String nameAr;
  final String nameUr;
  final String namePs;
  final int ayahCount;
  final String revelation;

  Surah({
    required this.id,
    required this.nameAr,
    required this.nameUr,
    required this.namePs,
    required this.ayahCount,
    required this.revelation,
  });

  String localizedName(String lang) => lang == 'ps' ? namePs : nameUr;

  factory Surah.fromMap(Map<String, dynamic> map) {
    return Surah(
      id: map['id'] as int,
      nameAr: map['name_ar'] as String,
      nameUr: map['name_ur'] as String,
      namePs: map['name_ps'] as String,
      ayahCount: map['ayah_count'] as int,
      revelation: map['revelation'] as String,
    );
  }
}

class Ayah {
  final int id;
  final int surahId;
  final int ayahNo;
  final String textAr;
  final String translation;
  final bool isPashtoFallback;

  Ayah({
    required this.id,
    required this.surahId,
    required this.ayahNo,
    required this.textAr,
    required this.translation,
    this.isPashtoFallback = false,
  });
}

class TafseerBook {
  final int id;
  final String key;
  final String nameUr;
  final String namePs;
  final String author;
  final String lang;

  TafseerBook({
    required this.id,
    required this.key,
    required this.nameUr,
    required this.namePs,
    required this.author,
    required this.lang,
  });

  String localizedName(String langCode) => langCode == 'ps' ? namePs : nameUr;

  factory TafseerBook.fromMap(Map<String, dynamic> map) {
    return TafseerBook(
      id: map['id'] as int,
      key: map['key'] as String,
      nameUr: map['name_ur'] as String? ?? '',
      namePs: map['name_ps'] as String? ?? '',
      author: map['author'] as String? ?? '',
      lang: map['lang'] as String? ?? 'ur',
    );
  }
}

class QuranRepository {
  Future<List<Surah>> getSurahs() async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query('surahs', orderBy: 'id ASC');
    return maps.map((m) => Surah.fromMap(m)).toList();
  }

  Future<Surah?> getSurahById(int id) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query('surahs', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Surah.fromMap(maps.first);
  }

  Future<List<Ayah>> getAyahsForSurah(int surahId, String lang, {String translator = 'junagarhi'}) async {
    final db = await DatabaseService.instance.database;
    final query = '''
      SELECT 
        a.id, a.surah_id, a.ayah_no, a.text_ar,
        COALESCE(
          (SELECT text FROM translations WHERE ayah_id = a.id AND lang = ? AND translator = ?),
          (SELECT text FROM translations WHERE ayah_id = a.id AND lang = ?),
          (SELECT text FROM translations WHERE ayah_id = a.id AND lang = 'ur' LIMIT 1),
          'ترجمہ دستیاب نہیں ہے'
        ) AS translation,
        (SELECT COUNT(*) FROM translations WHERE ayah_id = a.id AND lang = ?) AS lang_match_count
      FROM ayahs a
      WHERE a.surah_id = ?
      ORDER BY a.ayah_no ASC
    ''';

    final results = await db.rawQuery(query, [lang, translator, lang, lang, surahId]);
    return results.map((row) {
      final langMatches = (row['lang_match_count'] as int? ?? 0) > 0;
      final isFallback = lang == 'ps' && !langMatches;
      return Ayah(
        id: row['id'] as int,
        surahId: row['surah_id'] as int,
        ayahNo: row['ayah_no'] as int,
        textAr: row['text_ar'] as String,
        translation: row['translation'] as String,
        isPashtoFallback: isFallback,
      );
    }).toList();
  }

  Future<List<TafseerBook>> getTafseerBooks() async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query('tafseer_books', orderBy: 'id ASC');
    return maps.map((m) => TafseerBook.fromMap(m)).toList();
  }

  Future<Map<String, dynamic>> getAyahTafseer(int ayahId, int bookId, String lang) async {
    final db = await DatabaseService.instance.database;
    final query = '''
      SELECT 
        COALESCE(
          (SELECT text FROM tafseer WHERE ayah_id = ? AND book_id = ?),
          (SELECT text FROM tafseer WHERE ayah_id = ? LIMIT 1),
          'تفسیر کا متن دستیاب نہیں ہے'
        ) AS text,
        (SELECT COUNT(*) FROM tafseer WHERE ayah_id = ? AND book_id = ?) AS text_exists
    ''';
    final res = await db.rawQuery(query, [ayahId, bookId, ayahId, ayahId, bookId]);
    final text = res.first['text'] as String;
    final textExists = (res.first['text_exists'] as int) > 0;

    return {
      'text': text,
      'isPashtoFallback': lang == 'ps' && bookId != 5 && textExists,
    };
  }

  Future<List<Ayah>> searchAyahsByText(String queryText, String lang) async {
    final db = await DatabaseService.instance.database;
    final sql = '''
      SELECT a.id, a.surah_id, a.ayah_no, a.text_ar, t.text AS translation
      FROM ayahs a
      JOIN translations t ON a.id = t.ayah_id
      WHERE t.text LIKE ?
      LIMIT 50
    ''';
    final results = await db.rawQuery(sql, ['%$queryText%']);
    return results.map((row) => Ayah(
      id: row['id'] as int,
      surahId: row['surah_id'] as int,
      ayahNo: row['ayah_no'] as int,
      textAr: row['text_ar'] as String,
      translation: row['translation'] as String,
    )).toList();
  }
}
