class Hymn {
  final String id;
  final int hymnNumber;
  final String title;
  final String? author;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<HymnVerse>? verses; // Optional, loaded separately

  Hymn({
    required this.id,
    required this.hymnNumber,
    required this.title,
    this.author,
    required this.createdAt,
    required this.updatedAt,
    this.verses,
  });

  factory Hymn.fromJson(Map<String, dynamic> json) {
    return Hymn(
      id: json['id'],
      hymnNumber: json['hymn_number'],
      title: json['title'],
      author: json['author'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      verses: json['hymn_verses'] != null
          ? (json['hymn_verses'] as List)
              .map((v) => HymnVerse.fromJson(v))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hymn_number': hymnNumber,
      'title': title,
      'author': author,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (verses != null)
        'hymn_verses': verses!.map((v) => v.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'Hymn{id: $id, hymnNumber: $hymnNumber, title: $title}';
  }
}

class HymnVerse {
  final String id;
  final String hymnId;
  final int verseNumber;
  final String verseType; // 'verse', 'chorus', 'bridge'
  final String verseText;
  final DateTime createdAt;

  HymnVerse({
    required this.id,
    required this.hymnId,
    required this.verseNumber,
    required this.verseType,
    required this.verseText,
    required this.createdAt,
  });

  factory HymnVerse.fromJson(Map<String, dynamic> json) {
    return HymnVerse(
      id: json['id'],
      hymnId: json['hymn_id'],
      verseNumber: json['verse_number'],
      verseType: json['verse_type'],
      verseText: json['verse_text'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hymn_id': hymnId,
      'verse_number': verseNumber,
      'verse_type': verseType,
      'verse_text': verseText,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isChorus => verseType == 'chorus';
  bool get isBridge => verseType == 'bridge';

  @override
  String toString() {
    return 'HymnVerse{verseNumber: $verseNumber, verseType: $verseType}';
  }
}
