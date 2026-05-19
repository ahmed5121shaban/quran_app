// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'القرآن الكريم';

  @override
  String get surahs => 'Surahs';

  @override
  String get juz => 'Juz';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get settings => 'Settings';

  @override
  String get continueReading => 'Continue Reading';

  @override
  String get lastRead => 'Last Read';

  @override
  String get noBookmarks => 'No bookmarks yet';

  @override
  String get searchSurah => 'Search surah...';

  @override
  String verseNumber(Object number) {
    return 'Verse $number';
  }

  @override
  String surahNumber(Object number) {
    return 'Surah $number';
  }

  @override
  String get page => 'Page';

  @override
  String get loading => 'Loading...';

  @override
  String get offline => 'Offline Mode';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get home => 'Home';

  @override
  String get readingProgress => 'Reading Progress';
}
