// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'القرآن الكريم';

  @override
  String get surahs => 'السور';

  @override
  String get juz => 'الأجزاء';

  @override
  String get bookmarks => 'الإشارات المرجعية';

  @override
  String get settings => 'الإعدادات';

  @override
  String get continueReading => 'تابع القراءة';

  @override
  String get lastRead => 'آخر قراءة';

  @override
  String get noBookmarks => 'لا توجد إشارات مرجعية';

  @override
  String get searchSurah => 'ابحث عن سورة...';

  @override
  String verseNumber(Object number) {
    return 'الآية $number';
  }

  @override
  String surahNumber(Object number) {
    return 'سورة $number';
  }

  @override
  String get page => 'الصفحة';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get offline => 'وضع عدم الاتصال';

  @override
  String get error => 'خطأ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get home => 'الرئيسية';

  @override
  String get readingProgress => 'تقدم القراءة';
}
