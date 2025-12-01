class Event {
  final String eventId;
  final String userId;
  final String title;
  final String date;
  final String type;
  final String memberId;
  final String? note;
  final int createdAt;
  final int updatedAt;
  final int? lastSyncedAt;
  final int isDeleted;

  Event({
    required this.eventId,
    required this.userId,
    required this.title,
    required this.date,
    required this.type,
    required this.memberId,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.lastSyncedAt,
    this.isDeleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'event_id': eventId,
      'user_id': userId,
      'title': title,
      'date': date,
      'type': type,
      'member_id': memberId,
      'note': note,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'last_synced_at': lastSyncedAt,
      'is_deleted': isDeleted,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      eventId: map['event_id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      date: map['date'] as String,
      type: map['type'] as String,
      memberId: map['member_id'] as String,
      note: map['note'] as String?,
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
      lastSyncedAt: map['last_synced_at'] as int?,
      isDeleted: map['is_deleted'] as int? ?? 0,
    );
  }

  Event copyWith({
    String? eventId,
    String? userId,
    String? title,
    String? date,
    String? type,
    String? memberId,
    String? note,
    int? createdAt,
    int? updatedAt,
    int? lastSyncedAt,
    int? isDeleted,
  }) {
    return Event(
      eventId: eventId ?? this.eventId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      date: date ?? this.date,
      type: type ?? this.type,
      memberId: memberId ?? this.memberId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  String toString() {
    return 'Event(eventId: $eventId, title: $title, type: $type, date: $date)';
  }
}

enum EventType {
  birthday('birthday'),
  wedding('wedding'),
  death('death'),
  anniversary('anniversary'),
  other('other');

  final String value;
  const EventType(this.value);

  static EventType fromString(String value) {
    return EventType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EventType.other,
    );
  }
}
