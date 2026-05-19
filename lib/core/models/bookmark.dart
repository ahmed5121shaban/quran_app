class Bookmark {
  final int surahNumber;
  final int verseNumber;
  final String surahName;
  final DateTime addedAt;

  Bookmark({
    required this.surahNumber,
    required this.verseNumber,
    required this.surahName,
    required this.addedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'surahNumber': surahNumber,
      'verseNumber': verseNumber,
      'surahName': surahName,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      surahNumber: json['surahNumber'] as int,
      verseNumber: json['verseNumber'] as int,
      surahName: json['surahName'] as String,
      addedAt: DateTime.parse(json['addedAt'] as String),
    );
  }
}
