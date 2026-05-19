import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/quran_provider.dart';
import '../reading/reading_screen.dart';

class BookmarksScreen extends StatelessWidget {
  final bool isDark;
  final Color fg;

  const BookmarksScreen({super.key, this.isDark = true, this.fg = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, p, _) {
        final isDark = p.isDark;
        return Scaffold(
          backgroundColor: isDark ? AppTheme.darkBg : AppTheme.paperBg,
          appBar: AppBar(title: const Text('الإشارات المرجعية')),
          body: p.bookmarks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bookmark_border, size: 80,
                          color: isDark ? Colors.white12 : Colors.black12),
                      const SizedBox(height: 16),
                      Text('لا توجد إشارات مرجعية',
                          style: TextStyle(
                              color: isDark ? Colors.white38 : Colors.black38, fontSize: 18)),
                      Text('اضغط على أيقونة bookmark بجانب الآية لإضافتها',
                          style: TextStyle(
                              color: isDark ? Colors.white24 : Colors.black26, fontSize: 14)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 20),
                  itemCount: p.bookmarks.length,
                  itemBuilder: (context, index) {
                    final b = p.bookmarks[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.gold.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            final surah = p.getSurahByNumber(b.surahNumber);
                            if (surah != null) {
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => ReadingScreen(surah: surah, initialVerse: b.verseNumber)));
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Directionality(
                              textDirection: TextDirection.rtl,
                              child: Row(
                                children: [
                                  Icon(Icons.bookmark, color: AppTheme.gold, size: 22),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(b.surahName,
                                            style: TextStyle(
                                                color: isDark ? Colors.white : Colors.black87,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                        Text('الآية ${b.verseNumber}',
                                            style: TextStyle(
                                                color: isDark ? Colors.white54 : Colors.black45,
                                                fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline,
                                        color: isDark ? Colors.white24 : Colors.black26,
                                        size: 20),
                                    onPressed: () => p.removeBookmark(b.surahNumber, b.verseNumber),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
