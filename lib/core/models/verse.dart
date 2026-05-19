class Verse {
  final int number;
  final int numberInSurah;
  final String text;
  final int surahNumber;
  final int page;

  Verse({
    required this.number,
    required this.numberInSurah,
    required this.text,
    required this.surahNumber,
    required this.page,
  });

  factory Verse.fromJson(Map<String, dynamic> json, int surahNumber) {
    return Verse(
      number: json['number'] as int,
      numberInSurah: json['numberInSurah'] as int? ?? (json['number'] as int),
      text: (json['text'] as String).trim(),
      surahNumber: surahNumber,
      page: json['page'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'numberInSurah': numberInSurah,
      'text': text,
      'surahNumber': surahNumber,
      'page': page,
    };
  }
}
