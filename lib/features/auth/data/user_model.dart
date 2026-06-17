class AppUser {
  const AppUser({required this.id, required this.username, required this.role});

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int,
      username: json['username'] as String,
      role: json['role'] as String,
    );
  }

  final int id;
  final String username;
  final String role;

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'role': role,
  };
}
