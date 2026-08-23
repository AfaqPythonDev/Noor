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
import 'hadith_repository.dart';

class HadithDetailScreen extends ConsumerStatefulWidget {
  final int bookId;
  final int chapterId;
  final HadithItem initialItem;
  final List<HadithItem> chapterHadiths;

  const HadithDetailScreen({
    super.key,
    required this.bookId,
    required this.chapterId,
    required this.initialItem,
    required this.chapterHadiths,
  });

  @override
  ConsumerState<HadithDetailScreen> createState() => _HadithDetailScreenState();
}

class _HadithDetailScreenState extends ConsumerState<HadithDetailScreen> {
  final HadithRepository _hadithRepo = HadithRepository();

  late int _currentIndex;
  late HadithItem _currentItem;
  List<SharhBook> _sharhBooks = [];
  int _selectedSharhBookId = 1;
  String _sharhText = '';
  bool _isPashtoFallback = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.initialItem;
    _currentIndex = widget.chapterHadiths.indexWhere((h) => h.id == _currentItem.id);
    if (_currentIndex == -1) _currentIndex = 0;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final settings = ref.read(settingsProvider);
    final sharhBooks = await _hadithRepo.getSharhBooksForHadith(widget.bookId);

    if (sharhBooks.isNotEmpty && !sharhBooks.any((b) => b.id == _selectedSharhBookId)) {
      _selectedSharhBookId = sharhBooks.first.id;
    }

    final freshItem = await _hadithRepo.getHadithByNumber(widget.bookId, _currentItem.hadithNo, settings.language);

    final data = await _hadithRepo.getHadithSharh(
      _currentItem.id,
      _selectedSharhBookId,
      settings.language,
    );

    if (mounted) {
      setState(() {
        if (freshItem != null) {
          _currentItem = freshItem;
        }
        _sharhBooks = sharhBooks;
        _sharhText = data['text'] as String;
        _isPashtoFallback = data['isPashtoFallback'] as bool;
        _isLoading = false;
      });
    }
  }

  Future<void> _selectSharhBook(int bookId) async {
    setState(() {
      _selectedSharhBookId = bookId;
      _isLoading = true;
    });
    final settings = ref.read(settingsProvider);
    final data = await _hadithRepo.getHadithSharh(_currentItem.id, bookId, settings.language);
    if (mounted) {
      setState(() {
        _sharhText = data['text'] as String;
        _isPashtoFallback = data['isPashtoFallback'] as bool;
        _isLoading = false;
      });
    }
  }

  void _copyToClipboard() {
    final text = "حدیث نمبر ${_currentItem.hadithNo}\n${_currentItem.textAr}\n\n${_currentItem.translation}";
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('متن نقل ہو گیا (Copied to clipboard)')),
    );
  }

  void _nextHadith() {
    if (_currentIndex < widget.chapterHadiths.length - 1) {
      setState(() {
        _currentIndex++;
        _currentItem = widget.chapterHadiths[_currentIndex];
      });
      _loadData();
    }
  }

  void _prevHadith() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _currentItem = widget.chapterHadiths[_currentIndex];
      });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);
    final fontScale = settings.fontMultiplier;

    final selectedSharh = _sharhBooks.firstWhere(
      (b) => b.id == _selectedSharhBookId,
      orElse: () => _sharhBooks.isNotEmpty
          ? _sharhBooks.first
          : SharhBook(id: 1, key: 'tashreeh_fawaid', nameUr: 'فوائد و تشریح', namePs: 'فوائد او تشریح', author: 'مجموعہ علمائے حدیث', hadithBookId: 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text("حدیث نمبر ${_currentItem.hadithNo}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            onPressed: _copyToClipboard,
            tooltip: "نقل کریں",
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  // Hadith Card
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RubElHizbIcon(number: _currentItem.hadithNo, size: 40),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _currentItem.grade,
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _currentItem.textAr,
                          style: AppTypography.hadithArabic(
                            fontSize: 22 * fontScale,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.right,
                        ),
                        const Divider(height: 24),
                        Text(
                          _currentItem.translation,
                          style: settings.language == 'ps'
                              ? AppTypography.pashtoText(fontSize: 16 * fontScale)
                              : AppTypography.urduText(fontSize: 16 * fontScale),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),

                  // Sharh Switcher Chips
                  if (_sharhBooks.length > 1)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: _sharhBooks.map((book) {
                          final isSelected = book.id == _selectedSharhBookId;
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(book.localizedName(settings.language)),
                              selected: isSelected,
                              onSelected: (_) => _selectSharhBook(book.id),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                  // Sharh Header (Name + Author)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedSharh.localizedName(settings.language),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.accentLight),
                            ),
                            Text(
                              selectedSharh.author,
                              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                            ),
                          ],
                        ),
                        if (_isPashtoFallback)
                          LanguageBadge(label: strings.pashtoFallbackBadge),
                      ],
                    ),
                  ),

                  // Sharh Body Content
                  Expanded(
                    child: AppCard(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      padding: const EdgeInsets.all(20),
                      child: SingleChildScrollView(
                        child: Text(
                          _sharhText,
                          style: settings.language == 'ps' && !_isPashtoFallback
                              ? AppTypography.pashtoText(fontSize: 17 * fontScale)
                              : AppTypography.urduText(fontSize: 17 * fontScale),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                  ),

                  // Bottom Navigation
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    color: Theme.of(context).cardTheme.color,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _currentIndex > 0 ? _prevHadith : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text("پچھلی حدیث"),
                        ),
                        Text("${_currentIndex + 1} / ${widget.chapterHadiths.length}"),
                        ElevatedButton.icon(
                          onPressed: _currentIndex < widget.chapterHadiths.length - 1 ? _nextHadith : null,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text("اگلی حدیث"),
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
