class Sermon {
  final String id;
  final String title;
  final String scriptureReference;
  final String content;
  final DateTime date;
  final String author;
  final DateTime createdAt;
  final DateTime updatedAt;

  Sermon({
    required this.id,
    required this.title,
    required this.scriptureReference,
    required this.content,
    required this.date,
    required this.author,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Sermon.fromJson(Map<String, dynamic> json) {
    return Sermon(
      id: json['id'],
      title: json['title'],
      scriptureReference: json['scripture_reference'],
      content: json['content'],
      date: DateTime.parse(json['date']),
      author: json['author'] ?? 'Daily Springs',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'scripture_reference': scriptureReference,
      'content': content,
      'date': date.toIso8601String().split('T')[0],
      'author': author,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Sermon{id: $id, title: $title, date: $date}';
  }
}
