import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import '../../shared/widgets/app_card.dart';
import 'chapter_list_screen.dart';
import 'hadith_detail_screen.dart';
import 'hadith_repository.dart';
import 'hadith_search_sheet.dart';

class HadithBooksScreen extends ConsumerStatefulWidget {
  const HadithBooksScreen({super.key});

  @override
  ConsumerState<HadithBooksScreen> createState() => _HadithBooksScreenState();
}

class _HadithBooksScreenState extends ConsumerState<HadithBooksScreen> {
  final HadithRepository _hadithRepo = HadithRepository();
  List<HadithBook> _books = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final list = await _hadithRepo.getHadithBooks();
    if (mounted) {
      setState(() {
        _books = list;
        _isLoading = false;
      });
    }
  }

  void _openSearchSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const HadithSearchSheet(),
    );

    if (result != null && mounted) {
      final bookId = result['bookId'] as int;
      final chapterId = result['chapterId'] as int;
      final item = result['hadithItem'] as HadithItem;

      final settings = ref.read(settingsProvider);
      final chapterHadiths = await _hadithRepo.getHadithsForChapter(bookId, chapterId, settings.language);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HadithDetailScreen(
              bookId: bookId,
              chapterId: chapterId,
              initialItem: item,
              chapterHadiths: chapterHadiths.isNotEmpty ? chapterHadiths : [item],
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.hadithTab),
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
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: _books.length,
                itemBuilder: (context, index) {
                  final book = _books[index];
                  return AppCard(
                    margin: EdgeInsets.zero,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChapterListScreen(book: book),
                        ),
                      );
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryLight.withOpacity(0.12),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            size: 36,
                            color: AppColors.accentLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          book.localizedName(settings.language),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          book.nameAr,
                          style: const TextStyle(color: AppColors.primaryLight, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "أحاديث: ${book.hadithCount}",
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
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
