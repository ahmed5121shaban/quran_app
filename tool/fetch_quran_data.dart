import 'dart:convert';
import 'dart:io';

const baseUrl = 'https://api.alquran.cloud/v1';

Future<void> main() async {
  print('Fetching Quran data from API...');

  final dir = Directory('assets/data/verses');
  if (!await dir.exists()) await dir.create(recursive: true);

  final surahs = await _fetchSurahs();
  print('Fetched ${surahs.length} surahs');

  final surahsFile = File('assets/data/surahs.json');
  await surahsFile.writeAsString(jsonEncode(surahs));
  print('Saved surahs.json');

  for (final s in surahs) {
    final num = s['number'] as int;
    final verses = await _fetchVerses(num);
    final file = File('assets/data/verses/$num.json');
    await file.writeAsString(jsonEncode(verses));
    print('Saved verses/$num.json (${verses.length} ayahs)');
    sleep(const Duration(milliseconds: 300));
  }

  print('Done! All data fetched and saved to assets/data/');
}

Future<List<Map<String, dynamic>>> _fetchSurahs() async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse('$baseUrl/surah'));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    final data = jsonDecode(body) as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  } finally {
    client.close();
  }
}

Future<List<Map<String, dynamic>>> _fetchVerses(int surahNumber) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.parse('$baseUrl/surah/$surahNumber'),
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    final data = jsonDecode(body) as Map<String, dynamic>;
    final surahData = data['data'] as Map<String, dynamic>;
    final ayahs = surahData['ayahs'] as List<dynamic>;
    return ayahs.cast<Map<String, dynamic>>();
  } finally {
    client.close();
  }
}
