import 'package:flutter/material.dart';

class AppStrings {
  final String lang;

  AppStrings(this.lang);

  static AppStrings of(BuildContext context, String lang) {
    return AppStrings(lang);
  }

  bool get isPashto => lang == 'ps';

  String get appName => 'نور';
  String get appSubtitle => 'قرآن • حدیث • تفسیر';
  String get quranTab => isPashto ? 'قرآن' : 'قرآن';
  String get hadithTab => isPashto ? 'حدیث' : 'حدیث';
  String get settingsTab => isPashto ? 'ترتیبات' : 'ترتیبات';
  String get surahSearchHint => isPashto ? 'سورت وپلټئ…' : 'سورت تلاش کریں…';
  String get hadithSearchHint => isPashto ? 'حدیث وپلټئ…' : 'حدیث تلاش کریں…';
  String get continueReading => isPashto ? 'لوستل دوام ورکړئ' : 'مطالعہ جاری رکھیں';
  String get makki => isPashto ? 'مکي' : 'مکی';
  String get madani => isPashto ? 'مدني' : 'مدنی';
  String ayahsCount(int count) => isPashto ? 'آیتونه: $count' : 'آیات: $count';
  String get search => isPashto ? 'پلټنه وکړئ' : 'تلاش کریں';
  String get selectSurah => isPashto ? 'سورت وټاکئ' : 'سورت منتخب کریں';
  String get ayahNumber => isPashto ? 'د ایت نمبر' : 'آیت نمبر';
  String invalidAyahError(int max) => isPashto ? 'په دې سورت کې یوازې $max ایتونه دي' : 'اس سورت میں صرف $max آیات ہیں';
  String get viewTafseer => isPashto ? 'تفسیر وګورئ ←' : 'تفسیر دیکھیں ←';
  String get selectBook => isPashto ? 'کتاب وټاکئ' : 'کتاب منتخب کریں';
  String get selectChapter => isPashto ? 'باب وټاکئ' : 'باب منتخب کریں';
  String get hadithNumber => isPashto ? 'د حدیث نمبر' : 'حدیث نمبر';
  String get language => isPashto ? 'ژبه' : 'زبان';
  String get theme => isPashto ? 'بڼه' : 'تھیم';
  String get fontSize => isPashto ? 'د ليکنې اندازه' : 'فونٹ سائز';
  String get lightMode => isPashto ? 'روښانه' : 'روشنی';
  String get darkMode => isPashto ? 'تیاره' : 'تاریکی';
  String get systemMode => isPashto ? 'سیسټم' : 'سسٹم';
  String get guestMode => isPashto ? 'د مېلمه په توګه دوام ورکړئ' : 'بطور مہمان جاری رکھیں';
  String get login => isPashto ? 'ننوتل' : 'لاگ ان کریں';
  String get signup => isPashto ? 'رجسټر شئ' : 'رجسٹر کریں';
  String get email => isPashto ? 'بریښنالیک' : 'ای میل';
  String get password => isPashto ? 'پټنوم' : 'پاس ورڈ';
  String get name => isPashto ? 'نوم' : 'نام';
  String get scholarsCredit => isPashto 
      ? 'د اهل سنت والجماعت (حنفي) علماوو معتبر تفاسیر او شروح' 
      : 'اہل سنت والجماعت (حنفی) علماء کرام کے مستند تفاسیر و شروح';
  String get pashtoFallbackBadge => 'تفسیر (اردو)';
  String get textSearchTab => isPashto ? 'د متن پلټنه' : 'متن کی تلاش';
  String get filterSearchTab => isPashto ? 'د فلټر پلټنه' : 'فلٹر تلاش';
}
