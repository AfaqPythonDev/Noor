import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/language_badge.dart';
import '../../shared/widgets/rub_el_hizb_icon.dart';
import 'quran_repository.dart';

class AyahDetailScreen extends ConsumerStatefulWidget {
  final int surahId;
  final int ayahNo;

  const AyahDetailScreen({
    super.key,
    required this.surahId,
    required this.ayahNo,
  });

  @override
  ConsumerState<AyahDetailScreen> createState() => _AyahDetailScreenState();
}

class _AyahDetailScreenState extends ConsumerState<AyahDetailScreen> {
  final QuranRepository _quranRepo = QuranRepository();

  late int _currentSurahId;
  late int _currentAyahNo;
  Surah? _surah;
  Ayah? _ayah;
  List<TafseerBook> _tafseerBooks = [];
  int _selectedBookId = 1;
  String _tafseerText = '';
  bool _isPashtoFallback = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentSurahId = widget.surahId;
    _currentAyahNo = widget.ayahNo;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final settings = ref.read(settingsProvider);
    final surah = await _quranRepo.getSurahById(_currentSurahId);
    final ayahs = await _quranRepo.getAyahsForSurah(
      _currentSurahId,
      settings.language,
      translator: settings.translatorKey,
    );
    final books = await _quranRepo.getTafseerBooks();

    if (books.isNotEmpty && !books.any((b) => b.id == _selectedBookId)) {
      _selectedBookId = books.first.id;
    }

    Ayah? currentAyah;
    for (var a in ayahs) {
      if (a.ayahNo == _currentAyahNo) {
        currentAyah = a;
        break;
      }
    }
    currentAyah ??= ayahs.first;

    final tafseerData = await _quranRepo.getAyahTafseer(
      currentAyah.id,
      _selectedBookId,
      settings.language,
    );

    if (mounted) {
      setState(() {
        _surah = surah;
        _ayah = currentAyah;
        _tafseerBooks = books;
        _tafseerText = tafseerData['text'] as String;
        _isPashtoFallback = tafseerData['isPashtoFallback'] as bool;
        _isLoading = false;
      });
    }
  }

  Future<void> _selectTafseerBook(int bookId) async {
    setState(() {
      _selectedBookId = bookId;
      _isLoading = true;
    });
    final settings = ref.read(settingsProvider);
    if (_ayah != null) {
      final data = await _quranRepo.getAyahTafseer(_ayah!.id, bookId, settings.language);
      if (mounted) {
        setState(() {
          _tafseerText = data['text'] as String;
          _isPashtoFallback = data['isPashtoFallback'] as bool;
          _isLoading = false;
        });
      }
    }
  }

  void _copyToClipboard() {
    if (_ayah == null || _surah == null) return;
    final text = "${_surah!.nameAr} - آية $_currentAyahNo\n${_ayah!.textAr}\n\n${_ayah!.translation}";
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('متن نقل ہو گیا (Copied to clipboard)')),
    );
  }

  void _nextAyah() {
    if (_surah != null && _currentAyahNo < _surah!.ayahCount) {
      setState(() {
        _currentAyahNo++;
      });
      _loadData();
    }
  }

  void _prevAyah() {
    if (_currentAyahNo > 1) {
      setState(() {
        _currentAyahNo--;
      });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);
    final fontScale = settings.fontMultiplier;

    final selectedBook = _tafseerBooks.firstWhere(
      (b) => b.id == _selectedBookId,
      orElse: () => _tafseerBooks.isNotEmpty
          ? _tafseerBooks.first
          : TafseerBook(id: 1, key: 'maariful_quran', nameUr: 'معارف القرآن', namePs: 'معارف القرآن', author: 'مفتی محمد شفیعؒ', lang: 'ur'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_surah != null ? "${_surah!.localizedName(settings.language)} - آية $_currentAyahNo" : strings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            onPressed: _copyToClipboard,
            tooltip: "نقل کریں",
          ),
        ],
      ),
      body: _isLoading || _ayah == null
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  // Ayah Banner Card
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RubElHizbIcon(number: "$_currentAyahNo", size: 40),
                            Text(
                              _surah!.nameAr,
                              style: AppTypography.quranArabic(fontSize: 22, color: AppColors.primaryLight),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _ayah!.textAr,
                          style: AppTypography.quranArabic(
                            fontSize: 24 * fontScale,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.right,
                        ),
                        const Divider(height: 24),
                        Text(
                          _ayah!.translation,
                          style: settings.language == 'ps'
                              ? AppTypography.pashtoText(fontSize: 16 * fontScale)
                              : AppTypography.urduText(fontSize: 16 * fontScale),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),

                  // Tafseer Switcher Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: _tafseerBooks.map((book) {
                        final isSelected = book.id == _selectedBookId;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(book.localizedName(settings.language)),
                            selected: isSelected,
                            onSelected: (_) => _selectTafseerBook(book.id),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Tafseer Header (Book Name + Author always visible)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedBook.localizedName(settings.language),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.accentLight),
                            ),
                            Text(
                              selectedBook.author,
                              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                            ),
                          ],
                        ),
                        if (_isPashtoFallback)
                          LanguageBadge(label: strings.pashtoFallbackBadge),
                      ],
                    ),
                  ),

                  // Tafseer Text Content
                  Expanded(
                    child: AppCard(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      padding: const EdgeInsets.all(20),
                      child: SingleChildScrollView(
                        child: Text(
                          _tafseerText,
                          style: settings.language == 'ps' && !_isPashtoFallback
                              ? AppTypography.pashtoText(fontSize: 17 * fontScale)
                              : AppTypography.urduText(fontSize: 17 * fontScale),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                  ),

                  // Bottom Prev/Next Navigation
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    color: Theme.of(context).cardTheme.color,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _currentAyahNo > 1 ? _prevAyah : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text("پچھلی آیت"),
                        ),
                        Text("$_currentAyahNo / ${_surah!.ayahCount}"),
                        ElevatedButton.icon(
                          onPressed: _currentAyahNo < _surah!.ayahCount ? _nextAyah : null,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text("اگلی آیت"),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
