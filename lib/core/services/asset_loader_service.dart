import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/surah.dart';
import '../models/verse.dart';

class AssetLoaderService {
  Future<List<Surah>> loadSurahs() async {
    final jsonStr = await rootBundle.loadString('assets/data/surahs.json');
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => Surah.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Verse>> loadVerses(int surahNumber) async {
    final jsonStr = await rootBundle.loadString(
      'assets/data/verses/$surahNumber.json',
    );
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => Verse.fromJson(e as Map<String, dynamic>, surahNumber))
        .toList();
  }
}
