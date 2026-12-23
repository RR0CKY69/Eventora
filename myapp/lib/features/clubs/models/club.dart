class Club {
  const Club({
    required this.id,
    required this.name,
    required this.description,
    this.logoUrl,
    this.eventCount = 0,
    this.followerCount = 0,
  });

  factory Club.fromJson(Map<String, dynamic> json) => Club(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        logoUrl: json['logo_url'] as String?,
        eventCount: json['event_count'] as int? ?? 0,
        followerCount: json['follower_count'] as int? ?? 0,
      );

  final String id;
  final String name;
  final String description;
  final String? logoUrl;
  final int eventCount;
  final int followerCount;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
