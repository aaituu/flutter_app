class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.password,
    required this.selectedLevel,
    this.learningMode = 'Ежедневная практика',
  });

  final String name;
  final String email;
  final String password;
  final String selectedLevel;
  final String learningMode;

  AppUser copyWith({
    String? name,
    String? email,
    String? password,
    String? selectedLevel,
    String? learningMode,
  }) {
    return AppUser(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      selectedLevel: selectedLevel ?? this.selectedLevel,
      learningMode: learningMode ?? this.learningMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'selectedLevel': selectedLevel,
      'learningMode': learningMode,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      selectedLevel: json['selectedLevel'] as String? ?? 'A1',
      learningMode: json['learningMode'] as String? ?? 'Ежедневная практика',
    );
  }
}
