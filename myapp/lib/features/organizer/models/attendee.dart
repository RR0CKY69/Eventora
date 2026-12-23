class Attendee {
  const Attendee({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    this.checkedInAt,
  });

  factory Attendee.fromJson(Map<String, dynamic> json) => Attendee(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        status: json['status'] as String? ?? 'going',
        checkedInAt: json['checked_in_at'] == null
            ? null
            : DateTime.parse(json['checked_in_at'] as String),
      );

  final String id;
  final String name;
  final String email;
  final String status;
  final DateTime? checkedInAt;

  bool get isCheckedIn => checkedInAt != null;
  bool get isGoing => status == 'going';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
