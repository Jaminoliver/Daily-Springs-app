class MemoryVerse {
  final String id;
  final String verseText;
  final String scriptureReference;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;

  MemoryVerse({
    required this.id,
    required this.verseText,
    required this.scriptureReference,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MemoryVerse.fromJson(Map<String, dynamic> json) {
    return MemoryVerse(
      id: json['id'],
      verseText: json['verse_text'],
      scriptureReference: json['scripture_reference'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'verse_text': verseText,
      'scripture_reference': scriptureReference,
      'date': date.toIso8601String().split('T')[0], // Date only
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'MemoryVerse{id: $id, scriptureReference: $scriptureReference, date: $date}';
  }
}
