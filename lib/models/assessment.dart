enum AssessmentType { midterm, finalExam, quiz }

class Assessment {
  Assessment({
    required this.id,
    required this.courseId,
    required String title,
    required this.type,
    required this.scheduledAt,
    required String location,
    String seat = '',
    String topics = '',
    String notes = '',
    required this.preparation,
  }) : title = title.trim(),
       location = location.trim(),
       seat = seat.trim(),
       topics = topics.trim(),
       notes = notes.trim() {
    if (id.isEmpty ||
        courseId.isEmpty ||
        this.title.isEmpty ||
        this.location.isEmpty ||
        preparation < 0 ||
        preparation > 100) {
      throw ArgumentError('Invalid Assessment');
    }
  }

  final String id, courseId, title, location, seat, topics, notes;
  final AssessmentType type;
  final DateTime scheduledAt;
  final int preparation;

  Map<String, Object> toJson() => {
    'id': id,
    'courseId': courseId,
    'title': title,
    'type': type.name,
    'scheduledAt': scheduledAt.toUtc().toIso8601String(),
    'location': location,
    'seat': seat,
    'topics': topics,
    'notes': notes,
    'preparation': preparation,
  };

  factory Assessment.fromJson(Map<String, dynamic> json) => Assessment(
    id: json['id'] as String,
    courseId: json['courseId'] as String,
    title: json['title'] as String,
    type: AssessmentType.values.byName(json['type'] as String),
    scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
    location: json['location'] as String,
    seat: json['seat'] as String? ?? '',
    topics: json['topics'] as String? ?? '',
    notes: json['notes'] as String? ?? '',
    preparation: json['preparation'] as int,
  );
}
