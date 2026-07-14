// lib/models/user_model.dart
class UserModel {
  final String id;
  String username;
  final String email;
  String password;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'email': email,
        'password': password,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        username: map['username'] as String,
        email: map['email'] as String,
        password: map['password'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
