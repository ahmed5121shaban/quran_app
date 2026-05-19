import 'package:flutter/material.dart';
import '../../core/models/verse.dart';
import '../../core/theme/app_theme.dart';

class MushafPage extends StatelessWidget {
  final List<Verse> verses;
  final double fontSize;
  final String surahName;
  final int surahNumber;
  final int pageIndex;
  final int totalPages;
  final bool isDark;
  final bool showBismillah;

  const MushafPage({
    super.key,
    required this.verses,
    required this.surahName,
    required this.surahNumber,
    required this.pageIndex,
    required this.totalPages,
    this.fontSize = 24,
    this.isDark = false,
    this.showBismillah = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppTheme.darkBg : AppTheme.paperBg,
      child: SafeArea(
        child: Column(
          children: [
            if (showBismillah) _buildHeader(),
            Expanded(child: _buildTextArea()),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: isDark ? AppTheme.darkSurface : Colors.black,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            Text(
              '\u0628\u0650\u0633\u0652\u0645\u0650 \u0627\u0644\u0644\u064e\u0651\u0647\u0650 \u0627\u0644\u0631\u064e\u0651\u062d\u0652\u0645\u064e\u0670\u0646\u0650 \u0627\u0644\u0631\u064e\u0651\u062d\u0650\u064a\u0645\u0650',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize + 6,
                height: 1.6,
                color: AppTheme.gold,
                fontFamily: 'Traditional Arabic',
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'صفحة $pageIndex',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
            Text(
              '$pageIndex من $totalPages',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white30 : Colors.black26,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Verse> get _displayVerses {
    if (showBismillah && surahNumber == 1 && verses.isNotEmpty) {
      return verses.where((v) => v.numberInSurah > 1).toList();
    }
    return verses;
  }

  Widget _buildTextArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final display = _displayVerses;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SingleChildScrollView(
              child: SizedBox(
                width: constraints.maxWidth,
                child: display.isEmpty
                    ? const SizedBox.shrink()
                    : Text(
                        _buildText(display),
                        textAlign: TextAlign.justify,
                        softWrap: true,
                        style: TextStyle(
                          fontSize: fontSize,
                          height: 2,
                          color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                          fontFamily: 'Traditional Arabic',
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _buildText(List<Verse> verses) {
    return verses
        .map((v) => '${v.text}\u00A0۝${_arabicNumeral(v.numberInSurah)}')
        .join(' ');
  }

  String _arabicNumeral(int n) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => arabic[int.parse(c)]).join();
  }
}
