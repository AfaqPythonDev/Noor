import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/rub_el_hizb_icon.dart';
import 'quran_repository.dart';
import 'quran_search_sheet.dart';
import 'surah_reader_screen.dart';

class SurahListScreen extends ConsumerStatefulWidget {
  const SurahListScreen({super.key});

  @override
  ConsumerState<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends ConsumerState<SurahListScreen> {
  final QuranRepository _quranRepo = QuranRepository();
  final TextEditingController _filterController = TextEditingController();

  List<Surah> _allSurahs = [];
  List<Surah> _filteredSurahs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSurahs();
    _filterController.addListener(_onFilterChanged);
  }

  @override
  void dispose() {
    _filterController.removeListener(_onFilterChanged);
    _filterController.dispose();
    super.dispose();
  }

  Future<void> _loadSurahs() async {
    final list = await _quranRepo.getSurahs();
    if (mounted) {
      setState(() {
        _allSurahs = list;
        _filteredSurahs = list;
        _isLoading = false;
      });
    }
  }

  void _onFilterChanged() {
    final text = _filterController.text.trim().toLowerCase();
    if (text.isEmpty) {
      setState(() => _filteredSurahs = _allSurahs);
    } else {
      setState(() {
        _filteredSurahs = _allSurahs.where((s) {
          final idMatch = s.id.toString() == text;
          final nameArMatch = s.nameAr.contains(text);
          final nameUrMatch = s.nameUr.toLowerCase().contains(text);
          final namePsMatch = s.namePs.toLowerCase().contains(text);
          return idMatch || nameArMatch || nameUrMatch || namePsMatch;
        }).toList();
      });
    }
  }

  void _openSearchSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FractionallySizedBox(
        heightFactor: 0.85,
        child: QuranSearchSheet(),
      ),
    );

    if (result != null && mounted) {
      final surahId = result['surahId'] as int;
      final ayahNo = result['ayahNo'] as int;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SurahReaderScreen(
            surahId: surahId,
            initialAyahNo: ayahNo,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);

    final lastSurahId = int.tryParse(settings.lastReadSurahId) ?? 1;
    final lastAyahNo = settings.lastReadAyahNo;
    final lastSurah = _allSurahs.firstWhere(
      (s) => s.id == lastSurahId,
      orElse: () => Surah(id: 1, nameAr: 'الفاتحة', nameUr: 'الفاتحہ', namePs: 'الفاتحہ', ayahCount: 7, revelation: 'makki'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.quranTab),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: ElevatedButton.icon(
              onPressed: _openSearchSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentLight,
                foregroundColor: Colors.black,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              icon: const Icon(Icons.search, size: 18),
              label: Text(strings.search, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  // Sticky Continue Reading Banner
                  AppCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SurahReaderScreen(
                            surahId: lastSurah.id,
                            initialAyahNo: lastAyahNo,
                          ),
                        ),
                      );
                    },
                    color: AppColors.primaryLight,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bookmark_added_rounded, color: AppColors.accentLight, size: 36),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.continueReading,
                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                                Text(
                                  "${lastSurah.nameAr} (${lastSurah.localizedName(settings.language)}) — آیت $lastAyahNo",
                                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 18),
                      ],
                    ),
                  ),

                  // In-List Instant Filter Box
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: TextField(
                      controller: _filterController,
                      decoration: InputDecoration(
                        hintText: strings.surahSearchHint,
                        prefixIcon: const Icon(Icons.search, color: AppColors.primaryLight),
                        filled: true,
                        fillColor: Theme.of(context).cardTheme.color,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  // 114 Surah Cards List
                  Expanded(
                    child: ListView.builder(
                      itemCount: _filteredSurahs.length,
                      itemBuilder: (context, index) {
                        final surah = _filteredSurahs[index];
                        return AppCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SurahReaderScreen(surahId: surah.id),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              RubElHizbIcon(number: "${surah.id}"),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      surah.nameAr,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      "${surah.localizedName(settings.language)} • ${surah.revelation == 'makki' ? strings.makki : strings.madani} • ${strings.ayahsCount(surah.ayahCount)}",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.accentLight),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
