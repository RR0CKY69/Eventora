class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.clubId,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String? ?? 'student',
        clubId: json['club_id'] as String?,
      );

  final String id;
  final String name;
  final String email;
  final String role;
  final String? clubId;

  bool get isOrganizer => role == 'organizer' || role == 'admin';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'club_id': clubId,
      };
}
