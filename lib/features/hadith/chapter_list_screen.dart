import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/rub_el_hizb_icon.dart';
import 'hadith_list_screen.dart';
import 'hadith_repository.dart';

class ChapterListScreen extends ConsumerStatefulWidget {
  final HadithBook book;

  const ChapterListScreen({
    super.key,
    required this.book,
  });

  @override
  ConsumerState<ChapterListScreen> createState() => _ChapterListScreenState();
}

class _ChapterListScreenState extends ConsumerState<ChapterListScreen> {
  final HadithRepository _hadithRepo = HadithRepository();
  List<HadithChapter> _chapters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  Future<void> _loadChapters() async {
    final list = await _hadithRepo.getChaptersForBook(widget.book.id);
    if (mounted) {
      setState(() {
        _chapters = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.localizedName(settings.language)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
              textDirection: TextDirection.rtl,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _chapters.length,
                itemBuilder: (context, index) {
                  final chapter = _chapters[index];
                  final title = chapter.localizedTitle(settings.language);
                  return AppCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HadithListScreen(
                            bookId: widget.book.id,
                            chapterId: chapter.id,
                            chapterTitle: title,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        RubElHizbIcon(number: "${chapter.chapterNo}"),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                chapter.titleAr,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_back_ios_new, size: 16),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
