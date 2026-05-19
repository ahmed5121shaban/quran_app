import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/quran_provider.dart';
import '../surah_list/surah_list_screen.dart';
import '../reading/reading_screen.dart';
import '../bookmarks/bookmarks_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, p, _) {
        final isDark = p.isDark;
        final bg = isDark ? AppTheme.darkBg : AppTheme.paperBg;
        final fg = isDark ? Colors.white : Colors.black;

        return Scaffold(
          backgroundColor: bg,
          body: IndexedStack(
            index: _tab,
            children: [
              _HomePage(isDark: isDark, fg: fg),
              SurahListScreen(isDark: isDark, fg: fg),
              BookmarksScreen(isDark: isDark, fg: fg),
            ],
          ),
          bottomNavigationBar: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: BackdropFilter(
              filter: ColorFilter.mode(
                Colors.black.withValues(alpha: 0.2),
                BlendMode.srcOver,
              ),
              child: BottomNavigationBar(
                backgroundColor: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.85),
                currentIndex: _tab,
                onTap: (i) => setState(() => _tab = i),
                selectedItemColor: AppTheme.gold,
                unselectedItemColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.35),
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
                  BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), label: 'السور'),
                  BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), label: 'المحفوظات'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomePage extends StatelessWidget {
  final bool isDark;
  final Color fg;

  const _HomePage({required this.isDark, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, p, _) {
        return Scaffold(
          backgroundColor: isDark ? AppTheme.darkBg : AppTheme.paperBg,
          appBar: AppBar(
            title: const Text('القرآن الكريم'),
            actions: [
              IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: AppTheme.gold),
                onPressed: () => p.toggleTheme(),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _BismillahCard(isDark: isDark),
                const SizedBox(height: 20),
                if (p.lastReadSurah != null)
                  _ContinueCard(
                    provider: p,
                    isDark: isDark,
                    fg: fg,
                  ),
                const SizedBox(height: 20),
                _QuickSurahs(provider: p, isDark: isDark),
                if (p.bookmarks.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _RecentBookmarks(provider: p, isDark: isDark, fg: fg),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BismillahCard extends StatelessWidget {
  final bool isDark;

  const _BismillahCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.gold.withValues(alpha: 0.3),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const Text(
              'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
              style: TextStyle(
                fontSize: 24,
                color: AppTheme.gold,
                fontWeight: FontWeight.bold,
                fontFamily: 'Traditional Arabic',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'القرآن الكريم',
              style: TextStyle(
                fontSize: 28,
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'The Noble Quran',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final QuranProvider provider;
  final bool isDark;
  final Color fg;

  const _ContinueCard({
    required this.provider,
    required this.isDark,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final surah = provider.getSurahByNumber(provider.lastReadSurah!);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.gold.withValues(alpha: 0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (surah != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReadingScreen(
                    surah: surah,
                    initialVerse: provider.lastReadVerse ?? 1,
                  ),
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: [
                  Icon(Icons.play_circle_fill, color: AppTheme.gold, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('تابع القراءة',
                            style: TextStyle(color: isDark ? Colors.white54 : Colors.black45, fontSize: 12)),
                        Text(surah?.name ?? '',
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
                        if (provider.lastReadVerse != null)
                          Text('الآية ${provider.lastReadVerse}',
                              style: const TextStyle(color: AppTheme.gold, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickSurahs extends StatelessWidget {
  final QuranProvider provider;
  final bool isDark;

  const _QuickSurahs({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 12),
          child: Text('السور',
              style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: provider.surahs.length > 20 ? 20 : provider.surahs.length,
            itemBuilder: (context, index) {
              final s = provider.surahs[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ReadingScreen(surah: s))),
                  child: Container(
                    width: 90,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.gold.withValues(alpha: 0.15)),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(s.name,
                              style: const TextStyle(
                                  color: AppTheme.gold, fontSize: 15,
                                  fontFamily: 'Traditional Arabic', fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text(s.englishName,
                              style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 9),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RecentBookmarks extends StatelessWidget {
  final QuranProvider provider;
  final bool isDark;
  final Color fg;

  const _RecentBookmarks({required this.provider, required this.isDark, required this.fg});

  @override
  Widget build(BuildContext context) {
    final recent = provider.bookmarks.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 12),
          child: Text('آخر الإشارات',
              style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
        ),
        ...recent.map((b) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.1)),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    final surah = provider.getSurahByNumber(b.surahNumber);
                    if (surah != null) {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ReadingScreen(surah: surah, initialVerse: b.verseNumber)));
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        children: [
                          Icon(Icons.bookmark, color: AppTheme.gold, size: 18),
                          const SizedBox(width: 10),
                          Text('${b.surahName} - الآية ${b.verseNumber}',
                              style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )),
      ],
    );
  }
}
