class AppUser {
  final String id;
  final String? email;
  final String? fullName;
  final DateTime createdAt;
  final DateTime updatedAt;

  AppUser({
    required this.id,
    this.email,
    this.fullName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get displayName => fullName ?? email ?? 'User';

  @override
  String toString() {
    return 'AppUser{id: $id, email: $email, fullName: $fullName}';
  }
}
