import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/language_badge.dart';
import '../../shared/widgets/rub_el_hizb_icon.dart';
import 'ayah_detail_screen.dart';
import 'quran_repository.dart';

class SurahReaderScreen extends ConsumerStatefulWidget {
  final int surahId;
  final int initialAyahNo;

  const SurahReaderScreen({
    super.key,
    required this.surahId,
    this.initialAyahNo = 1,
  });

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final QuranRepository _quranRepo = QuranRepository();
  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();

  Surah? _surah;
  List<Ayah> _ayahs = [];
  bool _isLoading = true;
  int _currentVisibleAyah = 1;

  @override
  void initState() {
    super.initState();
    _loadSurahAndAyahs();
    _itemPositionsListener.itemPositions.addListener(_onScroll);
  }

  @override
  void dispose() {
    _itemPositionsListener.itemPositions.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isNotEmpty) {
      // +1 because index 0 is the Surah header card
      final minIndex = positions.where((p) => p.index > 0).map((p) => p.index).fold(1, (a, b) => a < b ? a : b);
      if (mounted && minIndex != _currentVisibleAyah) {
        setState(() {
          _currentVisibleAyah = minIndex;
        });
        ref.read(settingsProvider.notifier).saveLastRead("${widget.surahId}", minIndex);
      }
    }
  }

  Future<void> _loadSurahAndAyahs() async {
    final settings = ref.read(settingsProvider);
    final surah = await _quranRepo.getSurahById(widget.surahId);
    final ayahs = await _quranRepo.getAyahsForSurah(
      widget.surahId,
      settings.language,
      translator: settings.translatorKey,
    );

    if (mounted) {
      setState(() {
        _surah = surah;
        _ayahs = ayahs;
        _isLoading = false;
      });

      if (widget.initialAyahNo > 1 && widget.initialAyahNo <= ayahs.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollController.jumpTo(index: widget.initialAyahNo);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);
    final fontScale = settings.fontMultiplier;

    return Scaffold(
      appBar: AppBar(
        title: Text(_surah != null ? _surah!.localizedName(settings.language) : strings.appName),
      ),
      body: _isLoading || _surah == null
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
              textDirection: TextDirection.rtl,
              child: Stack(
                children: [
                  ScrollablePositionedList.builder(
                    itemScrollController: _scrollController,
                    itemPositionsListener: _itemPositionsListener,
                    itemCount: _ayahs.length + 1, // Header + Ayahs
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        // Surah Banner Header
                        return Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0B3D2E), Color(0xFF145A43)],
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                _surah!.nameAr,
                                style: AppTypography.quranArabic(fontSize: 32, color: AppColors.accentLight),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "${_surah!.localizedName(settings.language)} • ${_surah!.revelation == 'makki' ? strings.makki : strings.madani} • ${strings.ayahsCount(_surah!.ayahCount)}",
                                style: const TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                              if (widget.surahId != 9 && widget.surahId != 1) ...[
                                const SizedBox(height: 16),
                                Text(
                                  "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ",
                                  style: AppTypography.quranArabic(fontSize: 22, color: Colors.white),
                                ),
                              ],
                            ],
                          ),
                        );
                      }

                      final ayah = _ayahs[index - 1];
                      return AppCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AyahDetailScreen(
                                surahId: widget.surahId,
                                ayahNo: ayah.ayahNo,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                RubElHizbIcon(number: "${ayah.ayahNo}"),
                                if (ayah.isPashtoFallback)
                                  LanguageBadge(label: strings.pashtoFallbackBadge),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              ayah.textAr,
                              style: AppTypography.quranArabic(
                                fontSize: 24 * fontScale,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.right,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ayah.translation,
                              style: settings.language == 'ps'
                                  ? AppTypography.pashtoText(fontSize: 16 * fontScale)
                                  : AppTypography.urduText(fontSize: 16 * fontScale),
                              textAlign: TextAlign.right,
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                strings.viewTafseer,
                                style: const TextStyle(
                                  color: AppColors.accentLight,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Floating Ayah Pill indicator
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))
                        ],
                      ),
                      child: Text(
                        "${_surah!.nameAr} : $_currentVisibleAyah",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
