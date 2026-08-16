import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/rub_el_hizb_icon.dart';
import 'hadith_detail_screen.dart';
import 'hadith_repository.dart';

class HadithListScreen extends ConsumerStatefulWidget {
  final int bookId;
  final int chapterId;
  final String chapterTitle;

  const HadithListScreen({
    super.key,
    required this.bookId,
    required this.chapterId,
    required this.chapterTitle,
  });

  @override
  ConsumerState<HadithListScreen> createState() => _HadithListScreenState();
}

class _HadithListScreenState extends ConsumerState<HadithListScreen> {
  final HadithRepository _hadithRepo = HadithRepository();
  List<HadithItem> _hadiths = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHadiths();
  }

  Future<void> _loadHadiths() async {
    final settings = ref.read(settingsProvider);
    final list = await _hadithRepo.getHadithsForChapter(widget.bookId, widget.chapterId, settings.language);
    if (mounted) {
      setState(() {
        _hadiths = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapterTitle),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
              textDirection: TextDirection.rtl,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _hadiths.length,
                itemBuilder: (context, index) {
                  final hadith = _hadiths[index];
                  return AppCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HadithDetailScreen(
                            bookId: widget.bookId,
                            chapterId: widget.chapterId,
                            initialItem: hadith,
                            chapterHadiths: _hadiths,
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
                            RubElHizbIcon(number: hadith.hadithNo),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                hadith.grade,
                                style: const TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          hadith.textAr,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.hadithArabic(fontSize: 18, color: Theme.of(context).colorScheme.onSurface),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hadith.translation,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: settings.language == 'ps'
                              ? AppTypography.pashtoText(fontSize: 14)
                              : AppTypography.urduText(fontSize: 14),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
