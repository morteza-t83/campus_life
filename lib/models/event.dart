import 'dart:convert';

// Events have their own identity and do not belong to a Course or Semester.
enum EventCategory {
  academic,
  workshop,
  seminar,
  cultural,
  sports,
  personal,
  other,
}

class Event {
  Event({
    required this.id,
    required String title,
    required this.dateTime,
    this.description = '',
    this.location = '',
    this.organizer = '',
    this.category = EventCategory.personal,
    this.poster,
    this.reminderMinutes,
    this.useDefaultReminder = false,
  }) : title = title.trim() {
    if (id.isEmpty ||
        this.title.isEmpty ||
        (reminderMinutes != null &&
            (reminderMinutes! < 0 || useDefaultReminder))) {
      throw ArgumentError('Invalid Event');
    }
    if (poster != null) base64Decode(poster!);
  }
  final String id, title, description, location, organizer;
  final DateTime dateTime;
  final EventCategory category;
  final String? poster;
  final int? reminderMinutes;
  final bool useDefaultReminder;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dateTime': dateTime.toUtc().toIso8601String(),
    'location': location,
    'organizer': organizer,
    'category': category.name,
    'poster': poster,
    'reminderMinutes': reminderMinutes,
    'useDefaultReminder': useDefaultReminder,
  };
  factory Event.fromJson(Map<String, dynamic> json) => Event(
    id: json['id'] as String,
    title: json['title'] as String,
    dateTime: DateTime.parse(json['dateTime'] as String).toLocal(),
    description: json['description'] as String,
    location: json['location'] as String,
    organizer: json['organizer'] as String,
    category: EventCategory.values.byName(json['category'] as String),
    poster: json['poster'] as String?,
    reminderMinutes: json['reminderMinutes'] as int?,
    useDefaultReminder: json['useDefaultReminder'] as bool? ?? false,
  );
}
