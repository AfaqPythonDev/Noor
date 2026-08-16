import '../../core/db/database_service.dart';

class HadithBook {
  final int id;
  final String key;
  final String nameAr;
  final String nameUr;
  final String namePs;
  final int hadithCount;

  HadithBook({
    required this.id,
    required this.key,
    required this.nameAr,
    required this.nameUr,
    required this.namePs,
    required this.hadithCount,
  });

  String localizedName(String lang) => lang == 'ps' ? namePs : nameUr;

  factory HadithBook.fromMap(Map<String, dynamic> map) {
    return HadithBook(
      id: map['id'] as int,
      key: map['key'] as String,
      nameAr: map['name_ar'] as String? ?? '',
      nameUr: map['name_ur'] as String? ?? '',
      namePs: map['name_ps'] as String? ?? '',
      hadithCount: map['hadith_count'] as int? ?? 0,
    );
  }
}

class HadithChapter {
  final int id;
  final int bookId;
  final int chapterNo;
  final String titleAr;
  final String titleUr;
  final String titlePs;

  HadithChapter({
    required this.id,
    required this.bookId,
    required this.chapterNo,
    required this.titleAr,
    required this.titleUr,
    required this.titlePs,
  });

  String localizedTitle(String lang) => lang == 'ps' ? titlePs : titleUr;

  factory HadithChapter.fromMap(Map<String, dynamic> map) {
    return HadithChapter(
      id: map['id'] as int,
      bookId: map['book_id'] as int,
      chapterNo: map['chapter_no'] as int,
      titleAr: map['title_ar'] as String? ?? '',
      titleUr: map['title_ur'] as String? ?? '',
      titlePs: map['title_ps'] as String? ?? '',
    );
  }
}

class HadithItem {
  final int id;
  final int bookId;
  final int chapterId;
  final String hadithNo;
  final String textAr;
  final String grade;
  final String translation;
  final bool isPashtoFallback;

  HadithItem({
    required this.id,
    required this.bookId,
    required this.chapterId,
    required this.hadithNo,
    required this.textAr,
    required this.grade,
    required this.translation,
    this.isPashtoFallback = false,
  });
}

class SharhBook {
  final int id;
  final String key;
  final String nameUr;
  final String namePs;
  final String author;
  final int hadithBookId;

  SharhBook({
    required this.id,
    required this.key,
    required this.nameUr,
    required this.namePs,
    required this.author,
    required this.hadithBookId,
  });

  String localizedName(String lang) => lang == 'ps' ? namePs : nameUr;

  factory SharhBook.fromMap(Map<String, dynamic> map) {
    return SharhBook(
      id: map['id'] as int,
      key: map['key'] as String,
      nameUr: map['name_ur'] as String? ?? '',
      namePs: map['name_ps'] as String? ?? '',
      author: map['author'] as String? ?? '',
      hadithBookId: map['hadith_book_id'] as int? ?? 0,
    );
  }
}

class HadithRepository {
  Future<List<HadithBook>> getHadithBooks() async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query('hadith_books', orderBy: 'id ASC');
    return maps.map((m) => HadithBook.fromMap(m)).toList();
  }

  Future<List<HadithChapter>> getChaptersForBook(int bookId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query('hadith_chapters', where: 'book_id = ?', whereArgs: [bookId], orderBy: 'chapter_no ASC');
    return maps.map((m) => HadithChapter.fromMap(m)).toList();
  }

  Future<List<HadithItem>> getHadithsForChapter(int bookId, int chapterId, String lang) async {
    final db = await DatabaseService.instance.database;
    final query = '''
      SELECT 
        h.id, h.book_id, h.chapter_id, h.hadith_no, h.text_ar, h.grade,
        COALESCE(
          (SELECT text FROM hadith_translations WHERE hadith_id = h.id AND lang = ?),
          (SELECT text FROM hadith_translations WHERE hadith_id = h.id AND lang = 'ur'),
          'ترجمہ دستیاب نہیں ہے'
        ) AS translation,
        (SELECT COUNT(*) FROM hadith_translations WHERE hadith_id = h.id AND lang = ?) AS lang_match_count
      FROM hadiths h
      WHERE h.book_id = ? AND h.chapter_id = ?
      ORDER BY h.id ASC
    ''';

    final results = await db.rawQuery(query, [lang, lang, bookId, chapterId]);
    return results.map((row) {
      final langMatches = (row['lang_match_count'] as int? ?? 0) > 0;
      final isFallback = lang == 'ps' && !langMatches;
      return HadithItem(
        id: row['id'] as int,
        bookId: row['book_id'] as int,
        chapterId: row['chapter_id'] as int,
        hadithNo: row['hadith_no'] as String,
        textAr: row['text_ar'] as String,
        grade: row['grade'] as String? ?? 'صحیح',
        translation: row['translation'] as String,
        isPashtoFallback: isFallback,
      );
    }).toList();
  }

  Future<HadithItem?> getHadithByNumber(int bookId, String hadithNo, String lang) async {
    final db = await DatabaseService.instance.database;
    final query = '''
      SELECT 
        h.id, h.book_id, h.chapter_id, h.hadith_no, h.text_ar, h.grade,
        COALESCE(
          (SELECT text FROM hadith_translations WHERE hadith_id = h.id AND lang = ?),
          (SELECT text FROM hadith_translations WHERE hadith_id = h.id AND lang = 'ur'),
          'ترجمہ دستیاب نہیں ہے'
        ) AS translation
      FROM hadiths h
      WHERE h.book_id = ? AND h.hadith_no = ?
      LIMIT 1
    ''';
    final results = await db.rawQuery(query, [lang, bookId, hadithNo]);
    if (results.isEmpty) return null;
    final row = results.first;
    return HadithItem(
      id: row['id'] as int,
      bookId: row['book_id'] as int,
      chapterId: row['chapter_id'] as int,
      hadithNo: row['hadith_no'] as String,
      textAr: row['text_ar'] as String,
      grade: row['grade'] as String? ?? 'صحیح',
      translation: row['translation'] as String,
    );
  }

  Future<List<SharhBook>> getSharhBooksForHadith(int bookId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query('sharh_books', where: 'hadith_book_id = ? OR hadith_book_id = 0', orderBy: 'id ASC', whereArgs: [bookId]);
    return maps.map((m) => SharhBook.fromMap(m)).toList();
  }

  Future<Map<String, dynamic>> getHadithSharh(int hadithId, int sharhBookId, String lang) async {
    final db = await DatabaseService.instance.database;
    final query = '''
      SELECT 
        COALESCE(
          (SELECT text FROM sharh WHERE hadith_id = ? AND sharh_book_id = ?),
          (SELECT text FROM sharh WHERE hadith_id = ? LIMIT 1),
          'تشریح دستیاب نہیں ہے'
        ) AS text
    ''';
    final res = await db.rawQuery(query, [hadithId, sharhBookId, hadithId]);
    final text = res.first['text'] as String;
    return {
      'text': text,
      'isPashtoFallback': lang == 'ps',
    };
  }
}
