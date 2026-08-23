import os
import sqlite3
import sys

DB_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'assets', 'db')
DB_PATH = os.path.join(DB_DIR, 'noor.db')

def verify_database():
    if not os.path.exists(DB_PATH):
        print(f"ERROR: Database file does not exist at {DB_PATH}")
        sys.exit(1)
        
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    
    report = []
    has_errors = False
    
    # Check Surahs count
    cursor.execute("SELECT COUNT(*) FROM surahs")
    surah_count = cursor.fetchone()[0]
    report.append(f"Surahs count: {surah_count} (Expected: 114)")
    if surah_count != 114:
        has_errors = True
        
    # Check Ayahs count
    cursor.execute("SELECT COUNT(*) FROM ayahs")
    ayah_count = cursor.fetchone()[0]
    report.append(f"Ayahs count: {ayah_count} (Expected: 6236)")
    if ayah_count != 6236:
        has_errors = True
        
    # Check NULLs in Ayahs text
    cursor.execute("SELECT COUNT(*) FROM ayahs WHERE text_ar IS NULL OR TRIM(text_ar) = ''")
    null_ayahs = cursor.fetchone()[0]
    report.append(f"NULL/empty Arabic Ayahs: {null_ayahs} (Expected: 0)")
    if null_ayahs > 0:
        has_errors = True
        
    # Check Translations count
    cursor.execute("SELECT COUNT(*) FROM translations")
    trans_count = cursor.fetchone()[0]
    report.append(f"Translations count: {trans_count}")
    
    # Check Tafseer count
    cursor.execute("SELECT COUNT(*) FROM tafseer")
    tafseer_count = cursor.fetchone()[0]
    report.append(f"Tafseer count: {tafseer_count}")
    
    # Check Hadith books count
    cursor.execute("SELECT COUNT(*) FROM hadith_books")
    hbook_count = cursor.fetchone()[0]
    report.append(f"Hadith books count: {hbook_count} (Expected: 6)")
    if hbook_count != 6:
        has_errors = True
        
    # Check Hadiths count
    cursor.execute("SELECT COUNT(*) FROM hadiths")
    hadith_count = cursor.fetchone()[0]
    report.append(f"Hadiths count: {hadith_count}")
    if hadith_count == 0:
        has_errors = True

    # Check non-placeholder text
    cursor.execute("SELECT COUNT(*) FROM hadiths WHERE text_ar LIKE '%الحديث رقم%'")
    ph_hadiths = cursor.fetchone()[0]
    report.append(f"Placeholder Hadiths count: {ph_hadiths} (Expected: 0)")
    if ph_hadiths > 0:
        has_errors = True

    # Check Indexes
    cursor.execute("SELECT name FROM sqlite_master WHERE type='index'")
    indexes = [row[0] for row in cursor.fetchall()]
    report.append(f"Created indexes: {', '.join(indexes)}")

    print("\n--- NOOR DATABASE INTEGRITY REPORT ---")
    for item in report:
        print(f"  [VERIFIED] {item}" if not has_errors else f"  [CHECK] {item}")
    print("--------------------------------------\n")
    
    conn.close()
    if has_errors:
        print("DATABASE VERIFICATION FAILED!")
        sys.exit(1)
    else:
        print("DATABASE VERIFICATION PASSED SUCCESSFULLY!")

if __name__ == '__main__':
    verify_database()
