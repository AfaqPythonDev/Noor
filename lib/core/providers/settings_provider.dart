import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final String language; // 'ur' or 'ps'
  final ThemeMode themeMode; // light, dark, system
  final int fontSizeStep; // 1 to 5 (default 3)
  final String translatorKey; // 'junagarhi' or 'taqi_usmani'
  final String lastReadSurahId;
  final int lastReadAyahNo;

  const SettingsState({
    required this.language,
    required this.themeMode,
    required this.fontSizeStep,
    required this.translatorKey,
    required this.lastReadSurahId,
    required this.lastReadAyahNo,
  });

  double get fontMultiplier {
    switch (fontSizeStep) {
      case 1:
        return 0.85;
      case 2:
        return 0.95;
      case 3:
        return 1.0;
      case 4:
        return 1.15;
      case 5:
        return 1.30;
      default:
        return 1.0;
    }
  }

  SettingsState copyWith({
    String? language,
    ThemeMode? themeMode,
    int? fontSizeStep,
    String? translatorKey,
    String? lastReadSurahId,
    int? lastReadAyahNo,
  }) {
    return SettingsState(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      fontSizeStep: fontSizeStep ?? this.fontSizeStep,
      translatorKey: translatorKey ?? this.translatorKey,
      lastReadSurahId: lastReadSurahId ?? this.lastReadSurahId,
      lastReadAyahNo: lastReadAyahNo ?? this.lastReadAyahNo,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier()
      : super(const SettingsState(
          language: 'ur',
          themeMode: ThemeMode.system,
          fontSizeStep: 3,
          translatorKey: 'junagarhi',
          lastReadSurahId: '1',
          lastReadAyahNo: 1,
        )) {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('language') ?? 'ur';
    final themeStr = prefs.getString('themeMode') ?? 'system';
    final fontStep = prefs.getInt('fontSizeStep') ?? 3;
    final translator = prefs.getString('translatorKey') ?? 'junagarhi';
    final surahId = prefs.getString('lastReadSurahId') ?? '1';
    final ayahNo = prefs.getInt('lastReadAyahNo') ?? 1;

    ThemeMode mode;
    if (themeStr == 'light') {
      mode = ThemeMode.light;
    } else if (themeStr == 'dark') {
      mode = ThemeMode.dark;
    } else {
      mode = ThemeMode.system;
    }

    state = SettingsState(
      language: lang,
      themeMode: mode,
      fontSizeStep: fontStep,
      translatorKey: translator,
      lastReadSurahId: surahId,
      lastReadAyahNo: ayahNo,
    );
  }

  Future<void> setLanguage(String lang) async {
    state = state.copyWith(language: lang);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    String str = 'system';
    if (mode == ThemeMode.light) str = 'light';
    if (mode == ThemeMode.dark) str = 'dark';
    await prefs.setString('themeMode', str);
  }

  Future<void> setFontSizeStep(int step) async {
    state = state.copyWith(fontSizeStep: step);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('fontSizeStep', step);
  }

  Future<void> setTranslatorKey(String key) async {
    state = state.copyWith(translatorKey: key);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('translatorKey', key);
  }

  Future<void> saveLastRead(String surahId, int ayahNo) async {
    state = state.copyWith(lastReadSurahId: surahId, lastReadAyahNo: ayahNo);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastReadSurahId', surahId);
    await prefs.setInt('lastReadAyahNo', ayahNo);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
