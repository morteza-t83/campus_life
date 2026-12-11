class TimetableSession {
  TimetableSession({
    required this.id,
    required this.courseId,
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
    required this.room,
    required this.weekly,
  }) {
    if (id.isEmpty ||
        courseId.isEmpty ||
        weekday < 1 ||
        weekday > 7 ||
        startMinute < 0 ||
        endMinute >= 1440 ||
        startMinute >= endMinute) {
      throw ArgumentError('Invalid Timetable Session');
    }
  }

  final String id;
  final String courseId;
  final int weekday;
  final int startMinute;
  final int endMinute;
  final String room;
  final bool weekly;

  Map<String, Object> toJson() => {
    'id': id,
    'courseId': courseId,
    'weekday': weekday,
    'startMinute': startMinute,
    'endMinute': endMinute,
    'room': room,
    'weekly': weekly,
  };

  factory TimetableSession.fromJson(Map<String, dynamic> json) =>
      TimetableSession(
        id: json['id'] as String,
        courseId: json['courseId'] as String,
        weekday: json['weekday'] as int,
        startMinute: json['startMinute'] as int,
        endMinute: json['endMinute'] as int,
        room: json['room'] as String,
        weekly: json['weekly'] as bool,
      );
}
