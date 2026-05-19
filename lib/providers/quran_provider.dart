import 'package:flutter/material.dart';
import '../core/models/bookmark.dart';
import '../core/models/surah.dart';
import '../core/models/verse.dart';
import '../core/services/asset_loader_service.dart';

class QuranProvider extends ChangeNotifier {
  final AssetLoaderService _assets = AssetLoaderService();

  List<Surah> _surahs = [];
  List<Verse> _currentVerses = [];
  final List<Bookmark> _bookmarks = [];
  final Map<int, List<Verse>> _versesCache = {};

  bool _isLoading = false;
  String? _error;
  bool _isDark = false;

  int? _lastReadSurah;
  int? _lastReadVerse;

  List<Surah> get surahs => _surahs;
  List<Verse> get currentVerses => _currentVerses;
  List<Bookmark> get bookmarks => _bookmarks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isDark => _isDark;
  int? get lastReadSurah => _lastReadSurah;
  int? get lastReadVerse => _lastReadVerse;

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      _surahs = await _assets.loadSurahs();
      _error = null;
    } catch (e) {
      _error = 'فشل تحميل بيانات السور';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadVerses(int surahNumber) async {
    if (_versesCache.containsKey(surahNumber)) {
      _currentVerses = _versesCache[surahNumber]!;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final verses = await _assets.loadVerses(surahNumber);
      _currentVerses = verses;
      _versesCache[surahNumber] = verses;
    } catch (e) {
      _error = 'فشل تحميل الآيات';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void saveLastRead(int surahNumber, int verseNumber) {
    _lastReadSurah = surahNumber;
    _lastReadVerse = verseNumber;
    notifyListeners();
  }

  void toggleBookmark(int surahNumber, int verseNumber, String surahName) {
    final idx = _bookmarks.indexWhere(
      (b) => b.surahNumber == surahNumber && b.verseNumber == verseNumber,
    );
    if (idx != -1) {
      _bookmarks.removeAt(idx);
    } else {
      _bookmarks.add(Bookmark(
        surahNumber: surahNumber,
        verseNumber: verseNumber,
        surahName: surahName,
        addedAt: DateTime.now(),
      ));
    }
    notifyListeners();
  }

  bool isBookmarked(int surahNumber, int verseNumber) {
    return _bookmarks.any(
      (b) => b.surahNumber == surahNumber && b.verseNumber == verseNumber,
    );
  }

  void removeBookmark(int surahNumber, int verseNumber) {
    _bookmarks.removeWhere(
      (b) => b.surahNumber == surahNumber && b.verseNumber == verseNumber,
    );
    notifyListeners();
  }

  Surah? getSurahByNumber(int number) {
    try {
      return _surahs.firstWhere((s) => s.number == number);
    } catch (_) {
      return null;
    }
  }
}
