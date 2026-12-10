class Course {
  Course({
    required this.id,
    required this.semesterId,
    required String title,
    required String code,
    required String instructor,
    required this.credits,
    required String colorHex,
    String defaultRoom = '',
    required this.createdAt,
  }) : title = title.trim(),
       code = code.trim(),
       instructor = instructor.trim(),
       colorHex = colorHex.toUpperCase(),
       defaultRoom = defaultRoom.trim() {
    if (id.isEmpty ||
        semesterId.isEmpty ||
        this.title.isEmpty ||
        this.code.isEmpty ||
        this.instructor.isEmpty ||
        credits < 1 ||
        credits > 6 ||
        !RegExp(r'^#[0-9A-F]{6}$').hasMatch(this.colorHex)) {
      throw ArgumentError('Invalid Course');
    }
  }

  final String id;
  final String semesterId;
  final String title;
  final String code;
  final String instructor;
  final int credits;
  final String colorHex;
  final String defaultRoom;
  final DateTime createdAt;

  Map<String, Object> toJson() => {
    'id': id,
    'semesterId': semesterId,
    'title': title,
    'code': code,
    'instructor': instructor,
    'credits': credits,
    'colorHex': colorHex,
    'defaultRoom': defaultRoom,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] as String,
    semesterId: json['semesterId'] as String,
    title: json['title'] as String,
    code: json['code'] as String,
    instructor: json['instructor'] as String,
    credits: json['credits'] as int,
    colorHex: json['colorHex'] as String,
    defaultRoom: json['defaultRoom'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
