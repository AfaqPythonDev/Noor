import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import 'quran_repository.dart';

class QuranSearchSheet extends ConsumerStatefulWidget {
  const QuranSearchSheet({super.key});

  @override
  ConsumerState<QuranSearchSheet> createState() => _QuranSearchSheetState();
}

class _QuranSearchSheetState extends ConsumerState<QuranSearchSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final QuranRepository _quranRepo = QuranRepository();

  List<Surah> _surahs = [];
  Surah? _selectedSurah;
  final TextEditingController _ayahNoController = TextEditingController();
  final TextEditingController _textSearchController = TextEditingController();
  
  String? _filterError;
  List<Ayah> _searchResults = [];
  bool _isSearchingText = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    final list = await _quranRepo.getSurahs();
    if (mounted) {
      setState(() {
        _surahs = list;
        if (list.isNotEmpty) _selectedSurah = list.first;
      });
    }
  }

  void _onFilterSearch() {
    if (_selectedSurah == null) return;
    final ayahNo = int.tryParse(_ayahNoController.text.trim());
    if (ayahNo == null || ayahNo < 1 || ayahNo > _selectedSurah!.ayahCount) {
      final strings = AppStrings(ref.read(settingsProvider).language);
      setState(() {
        _filterError = strings.invalidAyahError(_selectedSurah!.ayahCount);
      });
      return;
    }
    setState(() => _filterError = null);
    
    // Navigate directly to Ayah Detail
    Navigator.pop(context, {
      'surahId': _selectedSurah!.id,
      'ayahNo': ayahNo,
    });
  }

  Future<void> _onTextSearch() async {
    final text = _textSearchController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSearchingText = true);
    final lang = ref.read(settingsProvider).language;
    final results = await _quranRepo.searchAyahsByText(text, lang);
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearchingText = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final strings = AppStrings(settings.language);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.search),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentLight,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: strings.filterSearchTab),
            Tab(text: strings.textSearchTab),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Filter Search
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.selectSurah,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.dividerLight),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Surah>(
                      value: _selectedSurah,
                      isExpanded: true,
                      items: _surahs.map((surah) {
                        return DropdownMenuItem<Surah>(
                          value: surah,
                          child: Text(
                            "${surah.id}. ${surah.localizedName(settings.language)} (${surah.nameAr}) - ${surah.ayahCount} ${strings.makki}",
                            style: const TextStyle(fontSize: 15),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedSurah = val;
                          _filterError = null;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  strings.ayahNumber,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ayahNoController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "مثلاً: 255",
                    errorText: _filterError,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _onFilterSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentLight,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    strings.search,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Tab 2: Text Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textSearchController,
                        decoration: InputDecoration(
                          hintText: "متن درج کریں…",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onSubmitted: (_) => _onTextSearch(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _onTextSearch,
                      style: IconButton.styleFrom(backgroundColor: AppColors.primaryLight),
                      icon: const Icon(Icons.search, color: Colors.white),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                if (_isSearchingText)
                  const CircularProgressIndicator()
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final item = _searchResults[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(
                              "${item.surahId}:${item.ayahNo} ${item.textAr}",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(item.translation),
                            onTap: () {
                              Navigator.pop(context, {
                                'surahId': item.surahId,
                                'ayahNo': item.ayahNo,
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
