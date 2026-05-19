import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/surah.dart';
import '../../core/models/verse.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/quran_provider.dart';
import '../widgets/mushaf_page.dart';

class ReadingScreen extends StatefulWidget {
  final Surah surah;
  final int initialVerse;

  const ReadingScreen({
    super.key,
    required this.surah,
    this.initialVerse = 1,
  });

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  bool _menuVisible = false;
  bool _loaded = false;
  double _fontSize = 24;

  List<List<Verse>> _pages = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadVerses());
  }

  Future<void> _loadVerses() async {
    final p = context.read<QuranProvider>();
    await p.loadVerses(widget.surah.number);
    if (!mounted) return;
    if (p.currentVerses.isEmpty) return;

    setState(() => _loaded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _splitPages());
  }

  void _splitPages() {
    final mq = MediaQuery.of(context);
    final hPad = 24.0 * 2;
    final vPad = 8.0 * 2;
    final footerH = 44.0;
    final safeH = mq.size.height - mq.padding.top - mq.padding.bottom;

    final availableW = mq.size.width - hPad;
    final availableH = safeH - footerH - vPad;

    final style = TextStyle(fontSize: _fontSize, height: 2.0);

    final pages = <List<Verse>>[];
    var i = 0;
    while (i < providerCurrentVerses.length) {
      final isFirstPage = pages.isEmpty && _shouldShowBismillah;
      final pageH = isFirstPage ? availableH - _headerHeight : availableH;

      var j = i + 1;
      while (j <= providerCurrentVerses.length) {
        final text = _buildText(providerCurrentVerses.sublist(i, j));
        final tp = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.justify,
        )..layout(maxWidth: availableW);
        if (tp.height <= pageH) {
          j++;
        } else {
          break;
        }
      }
      j--;
      if (j <= i) j = i + 1;
      pages.add(providerCurrentVerses.sublist(i, j));
      i = j;
    }

    int idx = 0;
    for (int k = 0; k < pages.length; k++) {
      if (pages[k].any((v) => v.numberInSurah == widget.initialVerse)) {
        idx = k;
        break;
      }
    }

    setState(() {
      _pages = pages;
      _currentPage = idx;
    });
    _pageController = PageController(initialPage: idx);
  }

  String _buildText(List<Verse> verses) {
    return verses
        .map((v) => '${v.text}\u00A0۝${_arabicNumeral(v.numberInSurah)}')
        .join(' ');
  }

  String _arabicNumeral(int n) {
    const a = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => a[int.parse(c)]).join();
  }

  bool get _shouldShowBismillah => widget.surah.number != 9;

  double get _headerHeight => _shouldShowBismillah
      ? (_fontSize + 6) * 1.6 + 58
      : 0.0;

  List<Verse> get providerCurrentVerses =>
      context.read<QuranProvider>().currentVerses;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleMenu() => setState(() => _menuVisible = !_menuVisible);
  void _hideMenu() {
    if (_menuVisible) setState(() => _menuVisible = false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, p, _) {
        final isDark = p.isDark;
        return Scaffold(
          backgroundColor: isDark ? AppTheme.darkBg : AppTheme.paperBg,
          body: Stack(
            children: [
              if (!_loaded)
                Center(
                  child: CircularProgressIndicator(
                    color: isDark ? AppTheme.gold : AppTheme.gold,
                  ),
                )
              else if (_pages.isEmpty)
                Center(
                  child: Text(
                    p.error ?? 'لا توجد آيات',
                    style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                  ),
                )
              else
                GestureDetector(
                  onTap: _toggleMenu,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (page) {
                      setState(() => _currentPage = page);
                      _hideMenu();
                      final v = _pages[page];
                      if (v.isNotEmpty) {
                        p.saveLastRead(widget.surah.number, v.first.numberInSurah);
                      }
                    },
                    itemCount: _pages.length,
                    itemBuilder: (_, index) => MushafPage(
                      verses: _pages[index],
                      fontSize: _fontSize,
                      surahName: widget.surah.name,
                      surahNumber: widget.surah.number,
                      pageIndex: index + 1,
                      totalPages: _pages.length,
                      isDark: isDark,
                      showBismillah: index == 0 && _shouldShowBismillah,
                    ),
                  ),
                ),
              if (_menuVisible) _buildOverlay(p, isDark),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverlay(QuranProvider p, bool isDark) {
    final cv = _pages.isNotEmpty ? _pages[_currentPage] : <Verse>[];
    final anyBm = cv.any((v) => p.isBookmarked(widget.surah.number, v.numberInSurah));

    return GestureDetector(
      onTap: _hideMenu,
      child: Container(
        color: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.35),
        child: Stack(
          children: [
            Positioned(
              top: 0, left: 0, right: 0,
              child: _buildTopBar(p, isDark),
            ),
            Positioned(
              left: 16, bottom: 24,
              child: _buildFloatingMenu(p, anyBm, isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(QuranProvider p, bool isDark) {
    final mq = MediaQuery.of(context);
    return Container(
      padding: EdgeInsets.only(
        top: mq.padding.top + 8,
        left: 16, right: 16, bottom: 12,
      ),
      decoration: BoxDecoration(
        color: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.7),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.gold.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_rounded,
                  color: isDark ? Colors.white70 : Colors.black54, size: 24),
              onPressed: () => Navigator.pop(context),
            ),
            const Spacer(),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.surah.name,
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 18,
                    fontFamily: 'Traditional Arabic',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'صفحة ${_currentPage + 1} من ${_pages.length}',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black45,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: Icon(Icons.dark_mode_outlined,
                  color: isDark ? AppTheme.gold : Colors.black45, size: 22),
              onPressed: () => p.toggleTheme(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingMenu(QuranProvider p, bool anyBm, bool isDark) {
    final bg = isDark ? Colors.black : Colors.white;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ColorFilter.mode(bg.withValues(alpha: 0.2), BlendMode.srcOver),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: bg.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _glassItem(
                icon: anyBm ? Icons.bookmark : Icons.bookmark_border,
                active: anyBm,
                onTap: () {
                  final v = _pages.isNotEmpty ? _pages[_currentPage] : <Verse>[];
                  if (v.isNotEmpty) {
                    p.toggleBookmark(widget.surah.number, v.first.numberInSurah, widget.surah.name);
                  }
                },
              ),
              _glassItem(icon: Icons.share, onTap: () {}),
              _glassItem(icon: Icons.info_outline_rounded, onTap: () {}),
              _glassItem(icon: Icons.grid_view_rounded, onTap: _showPagePicker),
              _glassItem(icon: Icons.text_fields, onTap: _showFontSizePicker),
              _glassItem(
                icon: isDark ? Icons.light_mode : Icons.dark_mode,
                onTap: () => p.toggleTheme(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassItem({
    required IconData icon,
    bool active = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: active ? AppTheme.gold : Colors.white70, size: 22),
        ),
      ),
    );
  }

  void _showPagePicker() {
    _hideMenu();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _PagePickerSheet(
        pages: _pages,
        currentPage: _currentPage,
        onPageSelected: (i) {
          _pageController.animateToPage(i,
              duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
        },
        surahName: widget.surah.name,
        isDark: context.read<QuranProvider>().isDark,
      ),
    );
  }

  void _showFontSizePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = context.read<QuranProvider>().isDark;
        final bg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F0E8);
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Container(
            height: 200,
            color: bg,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'حجم الخط',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                StatefulBuilder(
                  builder: (context, setLocal) {
                    return Column(
                      children: [
                        Slider(
                          value: _fontSize,
                          min: 16,
                          max: 40,
                          divisions: 12,
                          activeColor: AppTheme.gold,
                          inactiveColor: (isDark ? Colors.white : Colors.black)
                              .withValues(alpha: 0.2),
                          onChanged: (v) {
                            setState(() => _fontSize = v);
                            _splitPages();
                          },
                        ),
                        Text(
                          '${_fontSize.round()}',
                          style: TextStyle(
                            color: isDark ? Colors.white54 : Colors.black45,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PagePickerSheet extends StatelessWidget {
  final List<List<Verse>> pages;
  final int currentPage;
  final ValueChanged<int> onPageSelected;
  final String surahName;
  final bool isDark;

  const _PagePickerSheet({
    required this.pages,
    required this.currentPage,
    required this.onPageSelected,
    required this.surahName,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F0E8);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        height: 320,
        color: bg,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  '$surahName — ${pages.length} صفحة',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  childAspectRatio: 1.6,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  final cur = index == currentPage;
                  final firstVerse = pages[index].first;
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        onPageSelected(index);
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: cur
                              ? AppTheme.gold.withValues(alpha: 0.15)
                              : (isDark ? Colors.white : Colors.black)
                                  .withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: cur
                              ? Border.all(color: AppTheme.gold.withValues(alpha: 0.4))
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'آية ${firstVerse.numberInSurah}',
                            style: TextStyle(
                              color: cur
                                  ? AppTheme.gold
                                  : (isDark ? Colors.white60 : Colors.black45),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
