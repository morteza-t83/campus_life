import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Date-only Gregorian values use UTC midnight to avoid time-zone shifts.
DateTime semesterDate(DateTime value) =>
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
       startDate = semesterDate(startDate),
       endDate = semesterDate(endDate) {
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

/// One application-owned store. Native code only supplies the file location.
/// Canonical state changes after the file is saved, so failed saves are retryable.
class SemesterStore {
  SemesterStore._(this._file, this._data, this._semesters);

  final File _file;
  Map<String, dynamic> _data;
  List<Semester> _semesters;
  bool _saving = false;

  static Future<SemesterStore> open(File file) async {
    final Map<String, dynamic> data;
    if (await file.exists()) {
      data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (data['version'] != 1 || data['settings'] is! Map<String, dynamic>) {
        throw const FormatException('Unsupported local data');
      }
    } else {
      data = {
        'version': 1,
        'settings': {'locale': 'fa', 'theme': 'system'},
        'semesters': <dynamic>[],
      };
    }
    final semesters = (data['semesters'] as List)
        .map((value) => Semester.fromJson(value as Map<String, dynamic>))
        .toList();
    if (semesters.where((s) => !s.isArchived).length > 1 ||
        semesters.map((s) => s.id).toSet().length != semesters.length) {
      throw const FormatException('Inconsistent Semesters');
    }
    return SemesterStore._(file, data, List.unmodifiable(semesters));
  }

  List<Semester> get semesters => _semesters;
  Map<String, dynamic> get settings =>
      Map.unmodifiable(_data['settings'] as Map<String, dynamic>);
  Semester? get activeSemester =>
      _semesters.where((s) => !s.isArchived).firstOrNull;

  Future<Semester> createSemester({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (_saving || activeSemester != null) {
      throw StateError('Only one active Semester is allowed');
    }
    final random = Random.secure();
    final semester = Semester(
      id: List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
      title: title,
      startDate: startDate,
      endDate: endDate,
      createdAt: DateTime.now().toUtc(),
    );
    final updated = [..._semesters, semester];
    final data = {
      ..._data,
      'semesters': updated.map((s) => s.toJson()).toList(),
    };
    _saving = true;
    try {
      await _file.parent.create(recursive: true);
      final pending = File('${_file.path}.pending');
      await pending.writeAsString(jsonEncode(data), flush: true);
      await pending.rename(_file.path);
      _data = data;
      _semesters = List.unmodifiable(updated);
      return semester;
    } finally {
      _saving = false;
    }
  }
}
