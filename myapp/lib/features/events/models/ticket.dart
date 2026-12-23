class Ticket {
  const Ticket({
    required this.id,
    required this.eventId,
    required this.title,
    required this.status,
    required this.qrToken,
    required this.startsAt,
    required this.location,
    required this.clubName,
    this.category = 'other',
    this.coverUrl,
    this.checkedInAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
        id: json['id'] as String,
        eventId: json['event_id'] as String,
        title: json['title'] as String,
        status: json['status'] as String? ?? 'going',
        qrToken: json['qr_token'] as String,
        startsAt: DateTime.parse(json['starts_at'] as String),
        location: json['location'] as String? ?? '',
        clubName: json['club_name'] as String? ?? '',
        category: json['category'] as String? ?? 'other',
        coverUrl: json['cover_url'] as String?,
        checkedInAt: json['checked_in_at'] == null
            ? null
            : DateTime.parse(json['checked_in_at'] as String),
      );

  final String id;
  final String eventId;
  final String title;
  final String status;
  final String qrToken;
  final DateTime startsAt;
  final String location;
  final String clubName;
  final String category;
  final String? coverUrl;
  final DateTime? checkedInAt;

  bool get isCheckedIn => checkedInAt != null;
  bool get isWaitlist => status == 'waitlist';
}
