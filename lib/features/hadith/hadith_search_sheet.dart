import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import 'hadith_repository.dart';

class HadithSearchSheet extends ConsumerStatefulWidget {
  const HadithSearchSheet({super.key});

  @override
  ConsumerState<HadithSearchSheet> createState() => _HadithSearchSheetState();
}

class _HadithSearchSheetState extends ConsumerState<HadithSearchSheet> {
  final HadithRepository _hadithRepo = HadithRepository();

  List<HadithBook> _books = [];
  List<HadithChapter> _chapters = [];
  HadithBook? _selectedBook;
  HadithChapter? _selectedChapter;
  final TextEditingController _hadithNoController = TextEditingController();

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final books = await _hadithRepo.getHadithBooks();
    if (mounted) {
      setState(() {
        _books = books;
        if (books.isNotEmpty) {
          _selectedBook = books.first;
          _loadChapters(books.first.id);
        }
      });
    }
  }

  Future<void> _loadChapters(int bookId) async {
    final chapters = await _hadithRepo.getChaptersForBook(bookId);
    if (mounted) {
      setState(() {
        _chapters = chapters;
        _selectedChapter = chapters.isNotEmpty ? chapters.first : null;
      });
    }
  }

  void _onSearch() async {
    if (_selectedBook == null) return;
    final hadithNo = _hadithNoController.text.trim();
    if (hadithNo.isEmpty) {
      setState(() => _errorMessage = "براہ کرم حدیث نمبر درج کریں");
      return;
    }

    final lang = ref.read(settingsProvider).language;
    final item = await _hadithRepo.getHadithByNumber(_selectedBook!.id, hadithNo, lang);
    if (item != null && mounted) {
      Navigator.pop(context, {
        'bookId': _selectedBook!.id,
        'chapterId': item.chapterId,
        'hadithItem': item,
      });
    } else {
      setState(() => _errorMessage = "یہ حدیث نمبر اس کتاب میں نہیں ملا");
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            strings.search,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(strings.selectBook, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<HadithBook>(
            value: _selectedBook,
            items: _books.map((b) {
              return DropdownMenuItem(
                value: b,
                child: Text("${b.localizedName(settings.language)} (${b.nameAr})"),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() => _selectedBook = val);
                _loadChapters(val.id);
              }
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 16),
          Text(strings.selectChapter, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<HadithChapter>(
            value: _selectedChapter,
            items: _chapters.map((c) {
              return DropdownMenuItem(
                value: c,
                child: Text(c.localizedTitle(settings.language)),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedChapter = val),
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 16),
          Text(strings.hadithNumber, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _hadithNoController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "مثلاً: 1 یا 52",
              errorText: _errorMessage,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _onSearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentLight,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(strings.search, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
