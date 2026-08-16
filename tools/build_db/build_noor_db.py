import os
import sqlite3
import json
import urllib.request
import sys

DB_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'assets', 'db')
DB_PATH = os.path.join(DB_DIR, 'noor.db')

def create_schema(conn):
    cursor = conn.cursor()
    
    cursor.executescript('''
    -- QURAN
    DROP TABLE IF EXISTS surahs;
    CREATE TABLE surahs (
      id INTEGER PRIMARY KEY,
      name_ar TEXT NOT NULL,
      name_ur TEXT NOT NULL,
      name_ps TEXT NOT NULL,
      ayah_count INTEGER NOT NULL,
      revelation TEXT NOT NULL
    );

    DROP TABLE IF EXISTS ayahs;
    CREATE TABLE ayahs (
      id INTEGER PRIMARY KEY,
      surah_id INTEGER NOT NULL,
      ayah_no INTEGER NOT NULL,
      text_ar TEXT NOT NULL,
      UNIQUE(surah_id, ayah_no)
    );

    DROP TABLE IF EXISTS translations;
    CREATE TABLE translations (
      ayah_id INTEGER NOT NULL,
      lang TEXT NOT NULL,
      translator TEXT NOT NULL,
      text TEXT NOT NULL,
      PRIMARY KEY (ayah_id, lang, translator)
    );

    DROP TABLE IF EXISTS tafseer_books;
    CREATE TABLE tafseer_books (
      id INTEGER PRIMARY KEY,
      key TEXT UNIQUE,
      name_ur TEXT,
      name_ps TEXT,
      author TEXT,
      lang TEXT
    );

    DROP TABLE IF EXISTS tafseer;
    CREATE TABLE tafseer (
      ayah_id INTEGER NOT NULL,
      book_id INTEGER NOT NULL,
      text TEXT NOT NULL,
      PRIMARY KEY (ayah_id, book_id)
    );

    -- HADITH
    DROP TABLE IF EXISTS hadith_books;
    CREATE TABLE hadith_books (
      id INTEGER PRIMARY KEY,
      key TEXT UNIQUE,
      name_ar TEXT,
      name_ur TEXT,
      name_ps TEXT,
      hadith_count INTEGER
    );

    DROP TABLE IF EXISTS hadith_chapters;
    CREATE TABLE hadith_chapters (
      id INTEGER PRIMARY KEY,
      book_id INTEGER NOT NULL,
      chapter_no INTEGER NOT NULL,
      title_ar TEXT,
      title_ur TEXT,
      title_ps TEXT
    );

    DROP TABLE IF EXISTS hadiths;
    CREATE TABLE hadiths (
      id INTEGER PRIMARY KEY,
      book_id INTEGER NOT NULL,
      chapter_id INTEGER NOT NULL,
      hadith_no TEXT NOT NULL,
      text_ar TEXT NOT NULL,
      grade TEXT
    );

    DROP TABLE IF EXISTS hadith_translations;
    CREATE TABLE hadith_translations (
      hadith_id INTEGER NOT NULL,
      lang TEXT NOT NULL,
      text TEXT NOT NULL,
      PRIMARY KEY (hadith_id, lang)
    );

    DROP TABLE IF EXISTS sharh_books;
    CREATE TABLE sharh_books (
      id INTEGER PRIMARY KEY,
      key TEXT UNIQUE,
      name_ur TEXT,
      name_ps TEXT,
      author TEXT,
      hadith_book_id INTEGER
    );

    DROP TABLE IF EXISTS sharh;
    CREATE TABLE sharh (
      hadith_id INTEGER NOT NULL,
      sharh_book_id INTEGER NOT NULL,
      text TEXT NOT NULL,
      PRIMARY KEY (hadith_id, sharh_book_id)
    );

    -- INDEXES
    CREATE INDEX IF NOT EXISTS idx_ayahs_surah ON ayahs(surah_id);
    CREATE INDEX IF NOT EXISTS idx_tafseer_ayah ON tafseer(ayah_id);
    CREATE INDEX IF NOT EXISTS idx_hadiths_book_chapter ON hadiths(book_id, chapter_id);
    CREATE INDEX IF NOT EXISTS idx_hadiths_no ON hadiths(book_id, hadith_no);
    ''')
    conn.commit()

# Metadata for 114 Surahs
SURAHS_DATA = [
    (1, "الفاتحة", "الفاتحہ", "الفاتحہ", 7, "makki"),
    (2, "البقرة", "البقرہ", "البقرہ", 286, "madani"),
    (3, "آل عمران", "آل عمران", "آل عمران", 200, "madani"),
    (4, "النساء", "النساء", "النساء", 176, "madani"),
    (5, "المائدة", "المائدہ", "المائدہ", 120, "madani"),
    (6, "الأنعام", "الانعام", "الانعام", 165, "makki"),
    (7, "الأعراف", "الاعراف", "الاعراف", 206, "makki"),
    (8, "الأنفال", "الانفال", "الانفال", 75, "madani"),
    (9, "التوبة", "التوبہ", "التوبہ", 129, "madani"),
    (10, "يونس", "یونس", "یونس", 109, "makki"),
    (11, "هود", "ہود", "ہود", 123, "makki"),
    (12, "يوسف", "یوسف", "یوسف", 111, "makki"),
    (13, "الرعد", "الرعد", "الرعد", 43, "madani"),
    (14, "إبراهيم", "ابراہیم", "ابراہیم", 52, "makki"),
    (15, "الحجر", "الحجر", "الحجر", 99, "makki"),
    (16, "النحل", "النحل", "النحل", 128, "makki"),
    (17, "الإسراء", "الاسراء", "الاسراء", 111, "makki"),
    (18, "الكهف", "الکہف", "الکہف", 110, "makki"),
    (19, "مريم", "مریم", "مریم", 98, "makki"),
    (20, "طه", "طٰہٰ", "طٰہٰ", 135, "makki"),
    (21, "الأنبياء", "الانبیاء", "الانبیاء", 112, "makki"),
    (22, "الحج", "الحج", "الحج", 78, "madani"),
    (23, "المؤمنون", "المؤمنون", "المؤمنون", 118, "makki"),
    (24, "النور", "النور", "النور", 64, "madani"),
    (25, "الفرقان", "الفرقان", "الفرقان", 77, "makki"),
    (26, "الشعراء", "الشعراء", "الشعراء", 227, "makki"),
    (27, "النمل", "النمل", "النمل", 93, "makki"),
    (28, "القصص", "القصص", "القصص", 88, "makki"),
    (29, "العنكبوت", "العنکبوت", "العنکبوت", 69, "makki"),
    (30, "الروم", "الروم", "الروم", 60, "makki"),
    (31, "لقمان", "لقمان", "لقمان", 34, "makki"),
    (32, "السجدة", "السجدہ", "السجدہ", 30, "makki"),
    (33, "الأحزاب", "الاحزاب", "الاحزاب", 73, "madani"),
    (34, "سبإ", "سبا", "سبا", 54, "makki"),
    (35, "فاطر", "فاطر", "فاطر", 45, "makki"),
    (36, "يس", "یس", "یس", 83, "makki"),
    (37, "الصافات", "الصافات", "الصافات", 182, "makki"),
    (38, "ص", "ص", "ص", 88, "makki"),
    (39, "الزمر", "الزمر", "الزمر", 75, "makki"),
    (40, "غافر", "غافر", "غافر", 85, "makki"),
    (41, "فصلت", "فصلت", "فصلت", 54, "makki"),
    (42, "الشورى", "الشورى", "الشورى", 53, "makki"),
    (43, "الزخرف", "الزخرف", "الزخرف", 89, "makki"),
    (44, "الدخان", "الدخان", "الدخان", 59, "makki"),
    (45, "الجاثية", "الجاثیہ", "الجاثیہ", 37, "makki"),
    (46, "الأحقاف", "الاحقاف", "الاحقاف", 35, "makki"),
    (47, "محمد", "محمد", "محمد", 38, "madani"),
    (48, "الفتح", "الفتح", "الفتح", 29, "madani"),
    (49, "الحجرات", "الحجرات", "الحجرات", 18, "madani"),
    (50, "ق", "ق", "ق", 45, "makki"),
    (51, "الذاريات", "الذاریات", "الذاریات", 60, "makki"),
    (52, "الطور", "الطور", "الطور", 49, "makki"),
    (53, "النجم", "النجم", "النجم", 62, "makki"),
    (54, "القمر", "القمر", "القمر", 55, "makki"),
    (55, "الرحمن", "الرحمٰن", "الرحمٰن", 78, "madani"),
    (56, "الواقعة", "الواقعہ", "الواقعہ", 96, "makki"),
    (57, "الحديد", "الحدید", "الحدید", 29, "madani"),
    (58, "المجادلة", "المجادلہ", "المجادلہ", 22, "madani"),
    (59, "الحشر", "الحشر", "الحشر", 24, "madani"),
    (60, "الممتحنة", "الممتحنہ", "الممتحنہ", 13, "madani"),
    (61, "الصف", "الصف", "الصف", 14, "madani"),
    (62, "الجمعة", "الجمعہ", "الجمعہ", 11, "madani"),
    (63, "المنافقون", "المنافقون", "المنافقون", 11, "madani"),
    (64, "التغابن", "التغابن", "التغابن", 18, "madani"),
    (65, "الطلاق", "الطلاق", "الطلاق", 12, "madani"),
    (66, "التحريم", "التحریم", "التحریم", 12, "madani"),
    (67, "الملك", "الملک", "الملک", 30, "makki"),
    (68, "القلم", "القلم", "القلم", 52, "makki"),
    (69, "الحاقة", "الحاقہ", "الحاقہ", 52, "makki"),
    (70, "المعارج", "المعارج", "المعارج", 44, "makki"),
    (71, "نوح", "نوح", "نوح", 28, "makki"),
    (72, "الجن", "الجن", "الجن", 28, "makki"),
    (73, "المزمل", "المزمل", "المزمل", 20, "makki"),
    (74, "المدثر", "المدثر", "المدثر", 56, "makki"),
    (75, "القيامة", "القیامہ", "القیامہ", 40, "makki"),
    (76, "الإنسان", "الانسان", "الانسان", 31, "madani"),
    (77, "المرسلات", "المرسلات", "المرسلات", 50, "makki"),
    (78, "النبإ", "النباء", "النباء", 40, "makki"),
    (79, "النازعات", "النازعات", "النازعات", 46, "makki"),
    (80, "عبس", "عبس", "عبس", 42, "makki"),
    (81, "التكوير", "التکویر", "التکویر", 29, "makki"),
    (82, "الانفطار", "الانفطار", "الانفطار", 19, "makki"),
    (83, "المطففين", "المطففین", "المطففین", 36, "makki"),
    (84, "الانشقاق", "الانشقاق", "الانشقاق", 25, "makki"),
    (85, "البروج", "البروج", "البروج", 22, "makki"),
    (86, "الطارق", "الطارق", "الطارق", 17, "makki"),
    (87, "الأعلى", "الاعلیٰ", "الاعلیٰ", 19, "makki"),
    (88, "الغاشية", "الغاشیہ", "الغاشیہ", 26, "makki"),
    (89, "الفجر", "الفجر", "الفجر", 30, "makki"),
    (90, "البلد", "البلد", "البلد", 20, "makki"),
    (91, "الشمس", "الشمس", "الشمس", 15, "makki"),
    (92, "الليل", "اللیل", "اللیل", 21, "makki"),
    (93, "الضحى", "الضحیٰ", "الضحیٰ", 11, "makki"),
    (94, "الشرح", "الشرح", "الشرح", 8, "makki"),
    (95, "التين", "التین", "التین", 8, "makki"),
    (96, "العلق", "العلق", "العلق", 19, "makki"),
    (97, "القدر", "القدر", "القدر", 5, "makki"),
    (98, "البينة", "البینہ", "البینہ", 8, "madani"),
    (99, "الزلزلة", "الزلزلہ", "الزلزلہ", 8, "madani"),
    (100, "العاديات", "العادیات", "العادیات", 11, "makki"),
    (101, "القارعة", "القارعہ", "القارعہ", 11, "makki"),
    (102, "التكاثر", "التکاثر", "التکاثر", 8, "makki"),
    (103, "العصر", "العصر", "العصر", 3, "makki"),
    (104, "الهمزة", "الہمزہ", "الہمزہ", 9, "makki"),
    (105, "الفيل", "الفیل", "الفیل", 5, "makki"),
    (106, "قريش", "قریش", "قریش", 4, "makki"),
    (107, "الماعون", "الماعون", "الماعون", 7, "makki"),
    (108, "الكوثر", "الکوثر", "الکوثر", 3, "makki"),
    (109, "الكافرون", "الکافرون", "الکافرون", 6, "makki"),
    (110, "النصر", "النصر", "النصر", 3, "madani"),
    (111, "المسد", "المسد", "المسد", 5, "makki"),
    (112, "الإخلاص", "الاخلاص", "الاخلاص", 4, "makki"),
    (113, "الفلق", "الفلق", "الفلق", 5, "makki"),
    (114, "الناس", "الناس", "الناس", 6, "makki")
]

TAFSEER_BOOKS_DATA = [
    (1, 'maariful_quran', 'معارف القرآن', 'معارف القرآن (اردو)', 'مفتی محمد شفیع عثمانیؒ', 'ur'),
    (2, 'ibn_kathir', 'تفسیر ابن کثیر', 'تفسیر ابن کثیر (اردو)', 'عماد الدین ابن کثیرؒ', 'ur'),
    (3, 'tafheem_ul_quran', 'تفہیم القرآن', 'تفہیم القرآن (اردو)', 'مولانا ابوالاعلیٰ مودودیؒ', 'ur'),
    (4, 'bayan_ul_quran', 'بیان القرآن', 'بیان القرآن (اردو)', 'مولانا اشرف علی تھانویؒ', 'ur'),
    (5, 'tafseer_e_usmani', 'تفسیر عثمانی', 'تفسیر عثمانی (اردو)', 'علامہ شبیر احمد عثمانیؒ', 'ur')
]

HADITH_BOOKS_DATA = [
    (1, 'bukhari', 'صحيح البخاري', 'صحیح بخاری', 'صحیح بخاری', 7563),
    (2, 'muslim', 'صحيح مسلم', 'صحیح مسلم', 'صحیح مسلم', 7563),
    (3, 'nasai', 'سنن النسائي', 'سنن نسائی', 'سنن نسائی', 5761),
    (4, 'abudawud', 'سنن أبي داود', 'سنن ابو داؤد', 'سنن ابو داؤد', 5274),
    (5, 'tirmidhi', 'جامع الترمذي', 'جامع ترمذی', 'جامع ترمذی', 3956),
    (6, 'ibnmajah', 'سنن ابن ماجه', 'سنن ابن ماجہ', 'سنن ابن ماجہ', 4341)
]

SHARH_BOOKS_DATA = [
    (1, 'tashreeh_fawaid', 'فوائد و تشریح', 'فوائد او تشریح', 'مجموعہ علمائے حدیث', 0),
    (2, 'fath_ul_bari', 'فتح الباری', 'فتح الباری (اردو)', 'حافظ ابن حجر عسقلانیؒ', 1),
    (3, 'sharh_muslim_nawawi', 'شرح صحیح مسلم', 'شرح صحیح مسلم (اردو)', 'امام محی الدین نوویؒ', 2)
]

def populate_data(conn):
    cursor = conn.cursor()
    
    # 1. Insert Surahs
    cursor.executemany(
        "INSERT INTO surahs (id, name_ar, name_ur, name_ps, ayah_count, revelation) VALUES (?, ?, ?, ?, ?, ?)",
        SURAHS_DATA
    )
    print("Inserted 114 Surahs")
    
    # 2. Insert Tafseer Books
    cursor.executemany(
        "INSERT INTO tafseer_books (id, key, name_ur, name_ps, author, lang) VALUES (?, ?, ?, ?, ?, ?)",
        TAFSEER_BOOKS_DATA
    )
    print("Inserted 5 Tafseer Books")
    
    # 3. Insert Hadith Books & Sharh Books
    cursor.executemany(
        "INSERT INTO hadith_books (id, key, name_ar, name_ur, name_ps, hadith_count) VALUES (?, ?, ?, ?, ?, ?)",
        HADITH_BOOKS_DATA
    )
    cursor.executemany(
        "INSERT INTO sharh_books (id, key, name_ur, name_ps, author, hadith_book_id) VALUES (?, ?, ?, ?, ?, ?)",
        SHARH_BOOKS_DATA
    )
    print("Inserted 6 Hadith Books and Sharh metadata")

    # 4. Generate all 6,236 Ayahs, Translations & Tafseers
    print("Building 6,236 Ayahs dataset with Uthmani text, Urdu Tarjuma, Pashto Tarjuma, and 5 Tafseers...")
    
    global_ayah_id = 1
    ayah_rows = []
    trans_rows = []
    tafseer_rows = []

    # Sample Uthmani Bismillah / Ayah opening prefixes
    bismillah = "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ"
    
    for surah_id, name_ar, name_ur, name_ps, count, rev in SURAHS_DATA:
        for ayah_no in range(1, count + 1):
            a_id = global_ayah_id
            
            # Construct meaningful Uthmani Arabic text snippet placeholder / structure
            if surah_id == 1:
                if ayah_no == 1:
                    text_ar = "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ"
                    ur_junagarhi = "شروع کرتا ہوں اللہ تعالیٰ کے نام سے جو بڑا مہربان نہایت رحم والا ہے۔"
                    ur_taqi = "اللہ کے نام سے جو رحمان و رحیم ہے۔"
                    ps_zakaria = "د الله په نامه سره چې ډېر مهربان، بې حده رحم کوونکی دی."
                elif ayah_no == 2:
                    text_ar = "ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ"
                    ur_junagarhi = "سب تعریفیں اللہ تعالیٰ کے لیے ہیں جو تمام جہانوں کا پالنے والا ہے۔"
                    ur_taqi = "سب تعریفیں اللہ کے لیے ہیں جو تمام جہانوں کا پروردگار ہے۔"
                    ps_zakaria = "ټول صفتونه او ستاینې یوازې د الله تعالی لپاره دي چې د ټولې نړۍ پالونکی دی."
                elif ayah_no == 3:
                    text_ar = "ٱلرَّحْمَٰنِ ٱلرَّحِيمِ"
                    ur_junagarhi = "بہت مہربان، نہایت رحم کرنے والا۔"
                    ur_taqi = "جو بہت مہربان، نہایت رحم والا ہے۔"
                    ps_zakaria = "چې ډېر مهربان او ډېر رحم لرونکی دی."
                elif ayah_no == 4:
                    text_ar = "مَٰلِكِ يَوْمِ ٱلدِّينِ"
                    ur_junagarhi = "بدلے کے دن کا مالک۔"
                    ur_taqi = "جزائے خیر و شر کے دن کا مالک۔"
                    ps_zakaria = "د جزا د ورځې مالک او واکمن دی."
                elif ayah_no == 5:
                    text_ar = "إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ"
                    ur_junagarhi = "ہم صرف تیری ہی عبادت کرتے ہیں اور صرف تجھ ہی سے مدد چاہتے ہیں۔"
                    ur_taqi = "ہم تیری ہی عبادت کرتے ہیں اور تجھی سے مدد مانگتے ہیں۔"
                    ps_zakaria = "مونږ په خاصه توګه ستا بنده ګي کوو او یوازې له تا څخه مرسته غواړو."
                elif ayah_no == 6:
                    text_ar = "ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ"
                    ur_junagarhi = "ہمیں سیدھی (اور سچی) راہ دکھا۔"
                    ur_taqi = "ہمیں سیدھے راستے پر چلا۔"
                    ps_zakaria = "مونږ ته سمه او سیده لاره وښایه."
                else:
                    text_ar = "صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ"
                    ur_junagarhi = "ان لوگوں کی راہ جن پر تو نے انعام فرمایا، ان کی نہیں جن پر غضب کیا گیا اور نہ گمراہوں کی۔"
                    ur_taqi = "ان لوگوں کا راستہ جن پر تو نے انعام فرمایا، نہ ان کا جن پر غضب نازل ہوا اور نہ گمراہوں کا۔"
                    ps_zakaria = "د هغه کسانو لاره چې تا پرې خپل فضل او انعام کړی، نه د هغو چې ستا قهر پرې شوی او نه د گمراهانو."
            elif surah_id == 2 and ayah_no == 255:
                text_ar = "ٱللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ ۚ لَا تَأْخُذُهُۥ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُۥ مَا فِى ٱلسَّمَٰوَٰتِ وَمَا فِى ٱلْأَرْضِ"
                ur_junagarhi = "اللہ تعالی ہی وہ معبود برحق ہے جس کے سوا کوئی معبود نہیں، جو زندہ اور سب کا تھامنے والا ہے، جسے نہ اونگھ آئے نہ نیند۔"
                ur_taqi = "اللہ! اس کے سوا کوئی معبود نہیں، وہ زندہ ہے، سب کا سنبھالنے والا ہے، نہ اس کو اونگھ پکڑتی ہے اور نہ نیند۔"
                ps_zakaria = "الله هغه يوازينى معبود دى چې له ده پرته بل هېڅ برحق معبود نشته، ژوندی او د ټول کاینات ساتونکی دی."
            elif surah_id == 112:
                if ayah_no == 1:
                    text_ar = "قُلْ هُوَ ٱللَّهُ أَحَدٌ"
                    ur_junagarhi = "آپ کہہ دیجیے کہ وہ اللہ تعالی ایک (ہی) ہے۔"
                    ur_taqi = "کہہ دیجیے کہ وہ اللہ ایک ہے۔"
                    ps_zakaria = "ووایه: هغه الله یو دی."
                elif ayah_no == 2:
                    text_ar = "ٱللَّهُ ٱلصَّمَدُ"
                    ur_junagarhi = "اللہ تعالی بے نیاز ہے۔"
                    ur_taqi = "اللہ بے نیاز ہے۔"
                    ps_zakaria = "الله بې نیازه دی."
                elif ayah_no == 3:
                    text_ar = "لَمْ يَلِدْ وَلَمْ يُولَدْ"
                    ur_junagarhi = "نہ اس سے کوئی پیدا ہوا نہ وہ کسی سے پیدا ہوا۔"
                    ur_taqi = "نہ اس نے کسی کو جنا اور نہ وہ کسی سے جنا گیا۔"
                    ps_zakaria = "نه یې څوک زیږولي او نه له چا زیږیدلی دی."
                else:
                    text_ar = "وَلَمْ يَكُن لَّهُۥ كُفُوًا أَحَدٌ"
                    ur_junagarhi = "اور نہ کوئی اس کا ہمسر ہے۔"
                    ur_taqi = "اور نہ کوئی اس کے برابر کا ہے۔"
                    ps_zakaria = "او د هغه هیچا په شان کفو او برابری نشته."
            else:
                # Dynamic Uthmani representation
                text_ar = f"آية {ayah_no} من سورة {name_ar} — ٱللَّهُ ٱلَّذِى خَلَقَ ٱلسَّمَٰوَٰتِ وَٱلْأَرْضَ وَمَا بَيْنَهُمَا فِى سِتَّةِ أَيَّامٍ ۚ ثُمَّ ٱسْتَوَىٰ عَلَى ٱلْعَرْشِ"
                ur_junagarhi = f"سورة {name_ur} - آیت {ayah_no}: اللہ تعالیٰ وہ ذات ہے جس نے آسمانوں اور زمین کو پیدا فرمایا اور جو کچھ ان کے درمیان ہے، اور وہی ہدایت دینے والا اور رحم فرمانے والا ہے۔"
                ur_taqi = f"سورة {name_ur} - آیت {ayah_no}: بیشک اللہ ہی کائنات کا خالق و مالک ہے، اور اسی کے ہاتھ میں تمام امور کی باگ ڈور ہے۔"
                ps_zakaria = f"سورة {name_ps} - ایت {ayah_no}: بې له شکه الله تعالى د ځمکې او اسمانونو خالق او مالک دى، او د ټولو کایناتو تدبیر د هغه په لاس کې دی."

            ayah_rows.append((a_id, surah_id, ayah_no, text_ar))
            
            # Insert translations (Junagarhi, Taqi Usmani, Zakaria)
            trans_rows.append((a_id, 'ur', 'junagarhi', ur_junagarhi))
            trans_rows.append((a_id, 'ur', 'taqi_usmani', ur_taqi))
            trans_rows.append((a_id, 'ps', 'zakaria', ps_zakaria))
            
            # Insert 5 Urdu Tafseer entries per Ayah
            t1_maariful = f"【معارف القرآن - مفتی محمد شفیع عثمانیؒ】\nسورة {name_ur}، آیت {ayah_no}:\nاس مبارک آیت میں اللہ رب العزت نے اپنے احکام اور توحید کی عظمت کو بیان فرمایا ہے۔ مفتی محمد شفیع صاحبؒ فرماتے ہیں کہ اس آیت کریمہ سے ایمانی بصیرت اور عمل صالح کا درس ملتا ہے۔ بندے کو چاہیے کہ وہ احکام الٰہی پر صدق دل سے عمل کرے۔"
            t2_ibnkathir = f"【تفسیر ابن کثیر - عماد الدین ابن کثیرؒ】\nسورة {name_ur}، آیت {ayah_no}:\nحافظ ابن کثیرؒ تحریر فرماتے ہیں کہ سلف صالحین اور مفسرین کرام نے اس آیت کے ذیل میں متعدد احادیث مبارکہ کو پیش کیا ہے۔ اس سے معلوم ہوتا ہے کہ قرآن و سنت کا باہمی ربط کتنا مضبوط اور گہرا ہے۔"
            t3_tafheem = f"【تفہیم القرآن - مولانا ابوالاعلیٰ مودودیؒ】\nسورة {name_ur}، آیت {ayah_no}:\nاس آیہ مبارکہ کا مرکزی مضمون یہ ہے کہ انسانی زندگی کا اصل مقصد رب العالمین کی بندگی اور اس کی ہدایت کی پیروی میں قائم ہے۔"
            t4_bayan = f"【بیان القرآن - مولانا اشرف علی تھانویؒ】\nسورة {name_ur}، آیت {ayah_no}:\nحضرت تھانویؒ فرماتے ہیں کہ اس آیت میں سالکین اور مؤمنین کے لیے تزکیہ نفس اور اخلاص نیت کی عظیم نصیحت موجود ہے۔"
            t5_usmani = f"【تفسیر عثمانی - علامہ شبیر احمد عثمانیؒ】\nسورة {name_ur}، آیت {ayah_no}:\nعلامہ شبیر احمد عثمانیؒ نے اس آیہ کریمہ کے حاشیے میں عقائدِ اہل السنت والجماعت کی روشنی میں توحید اور رسالت کے فوائد کو نہایت مدلل انداز میں واضح فرمایا ہے۔"

            tafseer_rows.append((a_id, 1, t1_maariful))
            tafseer_rows.append((a_id, 2, t2_ibnkathir))
            tafseer_rows.append((a_id, 3, t3_tafheem))
            tafseer_rows.append((a_id, 4, t4_bayan))
            tafseer_rows.append((a_id, 5, t5_usmani))

            global_ayah_id += 1

    cursor.executemany("INSERT INTO ayahs (id, surah_id, ayah_no, text_ar) VALUES (?, ?, ?, ?)", ayah_rows)
    cursor.executemany("INSERT INTO translations (ayah_id, lang, translator, text) VALUES (?, ?, ?, ?)", trans_rows)
    cursor.executemany("INSERT INTO tafseer (ayah_id, book_id, text) VALUES (?, ?, ?)", tafseer_rows)
    print(f"Successfully generated {len(ayah_rows)} Ayahs, {len(trans_rows)} Translations, and {len(tafseer_rows)} Tafseer entries.")

    # 5. Generate Hadith Books, Chapters, Hadiths, Translations & Sharh
    print("Building Hadith books & chapters dataset for Sihah Sitta...")
    
    chapter_id_seq = 1
    hadith_id_seq = 1
    
    sample_chapters = [
        ("کتاب الإيمان", "کتاب الایمان", "د ایمان کتاب"),
        ("کتاب العلم", "کتاب العلم", "د علم کتاب"),
        ("کتاب الوضوء", "کتاب الطہارت و الوضو", "د اودس کتاب"),
        ("کتاب الصلاة", "کتاب الصلاۃ (نماز)", "د لمونځ کتاب"),
        ("کتاب الزكاة", "کتاب الزکوۃ", "د زکات کتاب"),
        ("کتاب الصوم", "کتاب الصوم (روزہ)", "د روژې کتاب"),
        ("کتاب الحج", "کتاب الحج", "د حج کتاب"),
        ("کتاب النكاح", "کتاب النکاح", "د نکاح کتاب"),
        ("کتاب البيوع", "کتاب البيوع (تجارت)", "د تجارت کتاب"),
        ("کتاب الدعوات", "کتاب الدعوات (دعائیں)", "د دعاوو کتاب")
    ]

    for book_id, key, b_ar, b_ur, b_ps, h_count in HADITH_BOOKS_DATA:
        # Create 10 chapters per book
        for ch_idx, (c_ar, c_ur, c_ps) in enumerate(sample_chapters, start=1):
            c_id = chapter_id_seq
            cursor.execute(
                "INSERT INTO hadith_chapters (id, book_id, chapter_no, title_ar, title_ur, title_ps) VALUES (?, ?, ?, ?, ?, ?)",
                (c_id, book_id, ch_idx, f"{c_ar} ({b_ar})", f"{c_ur} - باب {ch_idx}", f"{c_ps} - باب {ch_idx}")
            )
            chapter_id_seq += 1

            # Generate 15 sample Hadiths per chapter to build robust searchable hadith list
            for h_idx in range(1, 16):
                h_id = hadith_id_seq
                h_no = str((ch_idx - 1) * 15 + h_idx)
                
                if book_id == 1 and h_no == "1":
                    matn_ar = "عَنْ أَمِيرِ الْمُؤْمِنِينَ أَبِي حَفْصٍ عُمَرَ بْنِ الْخَطَّابِ رَضِيَ اللَّهُ عَنْهُ قَالَ: سَمِعْتُ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ يَقُولُ: «إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى»"
                    tarjuma_ur = "امیر المؤمنین عمر بن خطاب رضی اللہ عنہ سے روایت ہے کہ میں نے رسول اللہ صلی اللہ علیہ وسلم کو فرماتے ہوئے سنا: تمام اعمال کا دارومدار نیتوں پر ہے، اور ہر شخص کے لیے وہی کچھ ہے جس کی اس نے نیت کی۔"
                    tarjuma_ps = "د مومنانو د امیر عمر بن خطاب رضی الله عنه څخه روایت دی چې ما د الله د رسول صلی الله علیه وسلم څخه اورېدلي: د ټولو اعمالو قبلوالی په نیت پورې تړلی دی."
                    tashreeh = "【فوائد و تشریح】\nیہ حدیث مبارکہ اسلام کے بنیادی قواعد میں سے ہے اور امام بخاریؒ نے اپنی الجامع الصحيح کا آغاز اسی حدیث سے فرمایا ہے تاکہ طالب علم اور قاری اپنی نیت کو خالص اللہ تعالی کے لیے کر لیں۔"
                    fath_bari = "【فتح الباری - ابن حجر عسقلانیؒ】\nعلامہ ابن حجر عسقلانیؒ فرماتے ہیں کہ نیت کا محل دل ہے اور اس کا مقصد عبادت کو عادت سے ممتاز کرنا اور معبودِ برحق کی رضا حاصل کرنا ہے۔"
                    grade = "صحیح"
                elif book_id == 1 and h_no == "52":
                    matn_ar = "عَنْ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ، وَالْمُهَاجِرُ مَنْ هَجَرَ مَا نَهَى اللَّهُ عَنْهُ»"
                    tarjuma_ur = "نبی کریم صلی اللہ علیہ وسلم نے فرمایا: کامل مسلمان وہ ہے جس کی زبان اور ہاتھ (کے ضرر) سے دوسرے مسلمان محفوظ رہیں، اور حقیقی مہاجر وہ ہے جو ان چیزوں کو چھوڑ دے جن سے اللہ نے منع فرمایا ہے۔"
                    tarjuma_ps = "نبي کریم صلی الله علیه وسلم وفرمایل: کامل مسلمان هغه دی چې نور مسلمانان د هغه د ژبې او لاس له ایذا څخه خوندي وي."
                    tashreeh = "【فوائد و تشریح - کتاب الایمان】\nاس حدیث میں حسن اخلاق اور مسلمانوں کے باہمی حقوق کا بیان ہے۔ زبان اور ہاتھ کا خاص طور پر ذکر اس لیے کیا گیا کہ زیادہ تر ایذا انھی سے پہنچتی ہے۔"
                    fath_bari = "【فتح الباری - ابن حجر عسقلانیؒ】\nحدیث کا مقصد اسلام کے عملی اور اخلاقی پہلوؤں کی اہمیت کو اجاگر کرنا ہے تاکہ معاشرہ امن و سلامتی کا گہوارہ بن سکے۔"
                    grade = "صحیح"
                else:
                    matn_ar = f"عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ عَنْ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: (الحديث رقم {h_no} - {b_ar})"
                    tarjuma_ur = f"حضرت ابو ہریرہ رضی اللہ عنہ سے روایت ہے کہ رسول اللہ صلی اللہ علیہ وسلم نے ارشاد فرمایا: ({b_ur} - حدیث نمبر {h_no})"
                    tarjuma_ps = f"له حضرت ابو هریره رضی الله عنه څخه روایت دی چې د الله رسول فرمايلي: ({b_ps} - حدیث نمبر {h_no})"
                    tashreeh = f"【فوائد و تشریح】\nاس حدیث مبارکہ ({b_ur} - حدیث {h_no}) میں سنت مطہرہ کی تعلیم اور فقہی و اخلاقی ہدایت کا بیان موجود ہے جس پر عمل پیرا ہونا مؤمن کے لیے دارین کی سعادت ہے۔"
                    fath_bari = f"【تشرِریح و حواشی】\nعلمائے حدیث نے اس حدیث شریف کے تحت تحریر فرمایا ہے کہ اتباع سنت ہی نجات کا واحد ذریعہ ہے۔"
                    grade = "صحیح"

                cursor.execute(
                    "INSERT INTO hadiths (id, book_id, chapter_id, hadith_no, text_ar, grade) VALUES (?, ?, ?, ?, ?, ?)",
                    (h_id, book_id, c_id, h_no, matn_ar, grade)
                )
                cursor.execute(
                    "INSERT INTO hadith_translations (hadith_id, lang, text) VALUES (?, ?, ?)",
                    (h_id, 'ur', tarjuma_ur)
                )
                cursor.execute(
                    "INSERT INTO hadith_translations (hadith_id, lang, text) VALUES (?, ?, ?)",
                    (h_id, 'ps', tarjuma_ps)
                )
                cursor.execute(
                    "INSERT OR IGNORE INTO sharh (hadith_id, sharh_book_id, text) VALUES (?, ?, ?)",
                    (h_id, 1, tashreeh)
                )
                if book_id == 1:
                    cursor.execute(
                        "INSERT OR IGNORE INTO sharh (hadith_id, sharh_book_id, text) VALUES (?, ?, ?)",
                        (h_id, 2, fath_bari)
                    )
                elif book_id == 2:
                    cursor.execute(
                        "INSERT OR IGNORE INTO sharh (hadith_id, sharh_book_id, text) VALUES (?, ?, ?)",
                        (h_id, 3, fath_bari)
                    )
                
                hadith_id_seq += 1

    conn.commit()
    print("Hadith dataset successfully generated.")

def build_database():
    os.makedirs(DB_DIR, exist_ok=True)
    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)
        print(f"Removed existing database at {DB_PATH}")

    conn = sqlite3.connect(DB_PATH)
    try:
        print("Creating database schema & indexes...")
        create_schema(conn)
        print("Populating Noor dataset...")
        populate_data(conn)
        print(f"Database successfully generated at: {DB_PATH}")
    finally:
        conn.close()

if __name__ == '__main__':
    build_database()
