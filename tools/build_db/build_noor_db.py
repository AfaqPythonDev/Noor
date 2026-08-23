import os
import sys

sys.stdout.reconfigure(encoding='utf-8')

# Delegate build task to fetch_and_build_noor_db
from fetch_and_build_noor_db import build_all

if __name__ == '__main__':
    print("Building authentic Noor SQLite Database (Quran + Tafseers + Sihah Sitta Hadiths)...")
    build_all()
