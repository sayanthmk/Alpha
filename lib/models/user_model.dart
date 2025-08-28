class User {
  final String name;
  final String email;
  final String mobile;

  User({required this.name, required this.email, required this.mobile});

  factory User.fromJson(Map<String, dynamic> json) {
    final userProfile = json['user_profile'] as Map<String, dynamic>? ?? {};
    final firstName = json['first_name'] as String? ?? '';
    final lastName = json['last_name'] as String? ?? '';
    final fullName = '$firstName $lastName'.trim();

    return User(
      name: fullName.isEmpty ? (json['username'] ?? '') : fullName,
      email: json['email'] ?? '',
      mobile: userProfile['mobile'] ?? '',
    );
  }
}
