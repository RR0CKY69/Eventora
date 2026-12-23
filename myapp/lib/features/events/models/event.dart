class Event {
  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.startsAt,
    required this.clubName,
    required this.goingCount,
    this.endsAt,
    this.capacity,
    this.coverUrl,
    this.checkedInCount = 0,
    this.status = 'published',
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? 'other',
        location: json['location'] as String? ?? '',
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: json['ends_at'] == null
            ? null
            : DateTime.parse(json['ends_at'] as String),
        capacity: json['capacity'] as int?,
        coverUrl: json['cover_url'] as String?,
        clubName: json['club_name'] as String? ?? '',
        goingCount: json['going_count'] as int? ?? 0,
        checkedInCount: json['checked_in_count'] as int? ?? 0,
        status: json['status'] as String? ?? 'published',
      );

  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime startsAt;
  final DateTime? endsAt;
  final int? capacity;
  final String? coverUrl;
  final String clubName;
  final int goingCount;
  final int checkedInCount;
  final String status;

  bool get isFull => capacity != null && goingCount >= capacity!;
}
