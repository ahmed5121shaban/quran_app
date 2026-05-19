import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/surah.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/quran_provider.dart';
import '../widgets/surah_card.dart';
import '../reading/reading_screen.dart';

class SurahListScreen extends StatefulWidget {
  final bool isDark;
  final Color fg;

  const SurahListScreen({super.key, this.isDark = true, this.fg = Colors.white});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  final TextEditingController _search = TextEditingController();
  List<Surah> _filtered = [];
  bool _searching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = context.read<QuranProvider>();
    if (_filtered.isEmpty && p.surahs.isNotEmpty) _filtered = p.surahs;
  }

  void _filter(String q) {
    final p = context.read<QuranProvider>();
    setState(() {
      _filtered = q.isEmpty
          ? p.surahs
          : p.surahs.where((s) => s.name.contains(q) || s.englishName.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, p, _) {
        final isDark = p.isDark;
        if (_filtered.isEmpty && p.surahs.isNotEmpty) _filtered = p.surahs;

        return Scaffold(
          backgroundColor: isDark ? AppTheme.darkBg : AppTheme.paperBg,
          appBar: AppBar(
            title: _searching
                ? TextField(
                    controller: _search,
                    autofocus: true,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن سورة...',
                      hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
                      border: InputBorder.none,
                    ),
                    onChanged: _filter,
                  )
                : const Text('السور'),
            actions: [
              IconButton(
                icon: Icon(_searching ? Icons.close : Icons.search, color: AppTheme.gold),
                onPressed: () => setState(() {
                  _searching = !_searching;
                  if (!_searching) {
                    _search.clear();
                    _filter('');
                  }
                }),
              ),
            ],
          ),
          body: p.isLoading && p.surahs.isEmpty
              ? Center(child: CircularProgressIndicator(color: AppTheme.gold))
              : p.error != null && p.surahs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off, size: 64,
                              color: isDark ? Colors.white24 : Colors.black26),
                          const SizedBox(height: 16),
                          Text(p.error!,
                              style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => p.init(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.gold,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 20),
                      itemCount: _filtered.length,
                      itemBuilder: (context, index) => SurahCard(
                        surah: _filtered[index],
                        isDark: isDark,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReadingScreen(surah: _filtered[index]),
                          ),
                        ),
                      ),
                    ),
        );
      },
    );
  }
}
