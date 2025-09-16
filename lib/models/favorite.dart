class Favorite {
  final String id;
  final String userId;
  final String itemType; // 'sermon', 'hymn', 'verse'
  final String itemId;
  final DateTime createdAt;

  Favorite({
    required this.id,
    required this.userId,
    required this.itemType,
    required this.itemId,
    required this.createdAt,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'],
      userId: json['user_id'],
      itemType: json['item_type'],
      itemId: json['item_id'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'item_type': itemType,
      'item_id': itemId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isSermon => itemType == 'sermon';
  bool get isHymn => itemType == 'hymn';
  bool get isVerse => itemType == 'verse';

  @override
  String toString() {
    return 'Favorite{id: $id, itemType: $itemType, itemId: $itemId}';
  }
}
