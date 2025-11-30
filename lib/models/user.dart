// lib/models/user.dart

class User {
  String id;
  String username;
  String email;
  String role;
  String? avatarUrl; // 👈 optional (because stored in another table)

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.avatarUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final id = json['id'];

    return User(
      id: id is String ? id : id.toString(),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      role: (json['role'] as String?)?.toLowerCase() ?? 'user',
      avatarUrl: json['avatarUrl'], // backend may or may not send this
    );
  }

  bool get isAdmin => role == 'admin';

  void updateRole(String newRole) {
    role = newRole.toLowerCase();
  }
}
