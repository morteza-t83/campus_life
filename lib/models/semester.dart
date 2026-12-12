DateTime _gregorianDateAtUtcMidnight(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

class Semester {
  Semester({
    required this.id,
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    required this.createdAt,
    this.isArchived = false,
    this.totalCredits = 0,
    this.gpa,
  }) : title = title.trim(),
       startDate = _gregorianDateAtUtcMidnight(startDate),
       endDate = _gregorianDateAtUtcMidnight(endDate) {
    if (id.isEmpty ||
        this.title.isEmpty ||
        this.endDate.isBefore(this.startDate) ||
        totalCredits < 0 ||
        (gpa != null && !gpa!.isFinite)) {
      throw ArgumentError('Invalid Semester');
    }
  }

  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final bool isArchived;
  final int totalCredits;
  final double? gpa;

  Semester archive() => Semester(
    id: id,
    title: title,
    startDate: startDate,
    endDate: endDate,
    createdAt: createdAt,
    isArchived: true,
    totalCredits: totalCredits,
    gpa: gpa,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'isArchived': isArchived,
    'totalCredits': totalCredits,
    'gpa': gpa,
  };

  factory Semester.fromJson(Map<String, dynamic> json) => Semester(
    id: json['id'] as String,
    title: json['title'] as String,
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    isArchived: json['isArchived'] as bool,
    totalCredits: json['totalCredits'] as int,
    gpa: (json['gpa'] as num?)?.toDouble(),
  );
}
