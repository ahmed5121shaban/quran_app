class ApiConstants {
  static const String baseUrl = 'https://api.alquran.cloud/v1';
  static const String surahList = '$baseUrl/surah';
  static const String surahDetail = '$baseUrl/surah'; // /surah/{number}
  static const Duration timeout = Duration(seconds: 15);
}
