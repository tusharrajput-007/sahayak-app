class User {
  final String name;
  final String email;
  final String role;
  final List<String> permissions;

  User({
    required this.name,
    required this.email,
    required this.role,
    required this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'],
      email: json['email'],
      role: json['role']['name'],
      permissions: List<String>.from(json['permissions']),
    );
  }
}
