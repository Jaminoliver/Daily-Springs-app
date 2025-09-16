class DailyDeclaration {
  final String id;
  final int year;
  final String declarationText;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyDeclaration({
    required this.id,
    required this.year,
    required this.declarationText,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DailyDeclaration.fromJson(Map<String, dynamic> json) {
    return DailyDeclaration(
      id: json['id'],
      year: json['year'],
      declarationText: json['declaration_text'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'year': year,
      'declaration_text': declarationText,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'DailyDeclaration{id: $id, year: $year}';
  }
}
