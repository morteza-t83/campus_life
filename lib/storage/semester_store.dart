import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/semester.dart';
import '../models/student_profile.dart';
import '../models/course.dart';
import '../models/event.dart';
import '../models/assessment.dart';
import '../models/timetable_session.dart';
import '../models/project.dart';
import '../models/assignment.dart';
import '../models/reminder_timing.dart';
import '../models/activity.dart';
import 'activity_sources.dart';

const _backupVersion = 1;
const _backupApplication = 'ir.sharif.mp.s401105764';
const _backupCollections = [
  'semesters',
  'courses',
  'timetableSessions',
  'assignments',
  'projects',
  'assessments',
  'events',
];
const _portableSettings = [
  'locale',
  'theme',
  'weekStart',
  'reminderDefault',
  'reminderOverrides',
];

class ValidatedBackup {
  ValidatedBackup._(this._snapshot);

  final SemesterStore _snapshot;
}

class SemesterStore {
  SemesterStore._(
    this._file,
    this._data,
    this._semesters,
    this._courses,
    this._projects,
    this._profile,
  );

  final File _file;
  Map<String, dynamic> _data;
  List<Semester> _semesters;
  StudentProfile _profile;
  List<Course> _courses;
  List<Project> _projects;
  bool _saving = false;
  final _changes = StreamController<void>.broadcast();
  Stream<void> get changes => _changes.stream;

  Future<void> updateReminderTiming(int? minutes, {String? sourceKey}) async {
    if (minutes != null && minutes < reminderOff) {
      throw ArgumentError.value(minutes);
    }
    if (_saving) throw StateError('A save is already in progress');
    if (sourceKey case final key? when key.startsWith('event:')) {
      final id = key.substring('event:'.length);
      final event = events.firstWhere((event) => event.id == id);
      await saveEvent(
        Event.fromJson({
          ...event.toJson(),
          'reminderMinutes': minutes == reminderOff ? null : minutes,
          'useDefaultReminder': minutes == null,
        }),
      );
      return;
    }
    final overrides = Map<String, dynamic>.from(
      settings['reminderOverrides'] as Map? ?? {},
    );
    if (sourceKey != null) {
      if (minutes == null) {
        overrides.remove(sourceKey);
      } else {
        overrides[sourceKey] = minutes;
      }
    }
    await _save({
      ..._data,
      'settings': {
        ...settings,
        if (sourceKey == null) 'reminderDefault': minutes,
        'reminderOverrides': overrides,
      },
    });
  }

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
        'onboardingCompleted': false,
        'semesters': <dynamic>[],
      };
    }
    return _read(file, data);
  }

  static SemesterStore _read(File file, Map<String, dynamic> data) {
    final semesters = (data['semesters'] as List)
        .map((value) => Semester.fromJson(value as Map<String, dynamic>))
        .toList();
    if (semesters.where((s) => !s.isArchived).length > 1 ||
        semesters.map((s) => s.id).toSet().length != semesters.length) {
      throw const FormatException('Inconsistent Semesters');
    }
    final profile = StudentProfile.fromJson(
      data['profile'] as Map<String, dynamic>? ?? {},
    );
    final events = ((data['events'] as List?) ?? [])
        .map((value) => Event.fromJson(value as Map<String, dynamic>))
        .toList();
    if (events.map((event) => event.id).toSet().length != events.length) {
      throw const FormatException('Duplicate Events');
    }
    final courses = (data['courses'] as List? ?? [])
        .map((value) => Course.fromJson(value as Map<String, dynamic>))
        .toList();
    if (courses.map((c) => c.id).toSet().length != courses.length ||
        courses.any((c) => !semesters.any((s) => s.id == c.semesterId))) {
      throw const FormatException('Inconsistent Courses');
    }
    final sessions = _readTimetableSessions(data);
    final courseIds = courses.map((course) => course.id).toSet();
    if (sessions.map((session) => session.id).toSet().length !=
            sessions.length ||
        sessions.any((session) => !courseIds.contains(session.courseId))) {
      throw const FormatException('Inconsistent Timetable Sessions');
    }
    final assessments = ((data['assessments'] as List?) ?? [])
        .map((value) => Assessment.fromJson(value as Map<String, dynamic>))
        .toList();
    if (assessments.map((a) => a.id).toSet().length != assessments.length ||
        assessments.any((a) => !courses.any((c) => c.id == a.courseId))) {
      throw const FormatException('Inconsistent Assessments');
    }
    final projects = (data['projects'] as List? ?? [])
        .map((value) => Project.fromJson(value as Map<String, dynamic>))
        .toList();
    if (projects.map((p) => p.id).toSet().length != projects.length ||
        projects.any((p) => !courses.any((c) => c.id == p.courseId))) {
      throw const FormatException('Inconsistent Projects');
    }
    final assignments = (data['assignments'] as List? ?? [])
        .map((value) => Assignment.fromJson(value as Map<String, dynamic>))
        .toList();
    if (assignments.map((a) => a.id).toSet().length != assignments.length ||
        assignments.any((a) => !courses.any((c) => c.id == a.courseId))) {
      throw const FormatException('Inconsistent Assignments');
    }
    final derived = _deriveCredits(semesters, courses);
    return SemesterStore._(
      file,
      data,
      List.unmodifiable(derived),
      List.unmodifiable(courses),
      List.unmodifiable(projects),
      profile,
    );
  }

  static List<Semester> _deriveCredits(
    List<Semester> semesters,
    List<Course> courses,
  ) => semesters.map((semester) {
    final owned = courses.where((c) => c.semesterId == semester.id);
    // Legacy archived terms can retain supplied credits without Course records.
    if (owned.isEmpty && semester.isArchived) return semester;
    return Semester.fromJson({
      ...semester.toJson(),
      'totalCredits': owned.fold<int>(0, (sum, c) => sum + c.credits),
    });
  }).toList();

  List<Course> get activeCourses => coursesForSemester(activeSemester?.id);

  List<Course> coursesForSemester(String? semesterId) => List.unmodifiable(
    _courses.where((course) => course.semesterId == semesterId),
  );

  bool canEditCourse(String courseId) =>
      course(courseId).semesterId == activeSemester?.id;

  Course course(String id) => _courses.firstWhere((c) => c.id == id);

  static List<TimetableSession> _readTimetableSessions(
    Map<String, dynamic> data,
  ) => List.unmodifiable(
    ((data['timetableSessions'] as List?) ?? []).map(
      (value) => TimetableSession.fromJson(value as Map<String, dynamic>),
    ),
  );

  List<TimetableSession> get timetableSessions => _readTimetableSessions(_data);

  bool hasTimetableConflict({
    required int weekday,
    required int startMinute,
    required int endMinute,
    String? editingSessionId,
  }) {
    if (startMinute >= endMinute) return false;
    final activeCourseIds = activeCourses.map((course) => course.id).toSet();
    return timetableSessions.any(
      (session) =>
          session.id != editingSessionId &&
          activeCourseIds.contains(session.courseId) &&
          session.weekday == weekday &&
          startMinute < session.endMinute &&
          session.startMinute < endMinute,
    );
  }

  Future<void> saveTimetableSession(TimetableSession session) async {
    final owners = activeCourses.map((course) => course.id).toSet();
    final updated = [...timetableSessions];
    final index = updated.indexWhere((item) => item.id == session.id);
    if (_saving ||
        !owners.contains(session.courseId) ||
        (index >= 0 && !owners.contains(updated[index].courseId))) {
      throw StateError('Cannot save Timetable Session');
    }
    if (index < 0) {
      updated.add(session);
    } else {
      updated[index] = session;
    }
    await _save({
      ..._data,
      'timetableSessions': updated.map((item) => item.toJson()).toList(),
    });
  }

  List<Assessment> assessmentsFor(String courseId) => List.unmodifiable(
    assessments.where((a) => a.courseId == courseId).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt)),
  );

  List<Assessment> get assessments => List.unmodifiable(
    ((_data['assessments'] as List?) ?? []).map(
      (value) => Assessment.fromJson(value as Map<String, dynamic>),
    ),
  );

  Assessment assessment(String id) => assessments.firstWhere((a) => a.id == id);

  String newAssessmentId() => _newId();

  Future<void> saveAssessment(Assessment assessment) async {
    if (_saving) throw StateError('A save is already in progress');
    if (!canEditCourse(assessment.courseId)) {
      throw StateError('Cannot edit an Assessment outside the active Semester');
    }
    final updated = [...assessments];
    final index = updated.indexWhere((item) => item.id == assessment.id);
    if (index < 0) {
      updated.add(assessment);
    } else {
      if (updated[index].courseId != assessment.courseId) {
        throw StateError('Cannot move an Assessment to another Course');
      }
      updated[index] = assessment;
    }
    await _save({
      ..._data,
      'assessments': updated.map((a) => a.toJson()).toList(),
    });
  }

  List<Project> projectsForCourse(String courseId) => List.unmodifiable(
    _projects.where((project) => project.courseId == courseId),
  );

  Project project(String id) =>
      _projects.firstWhere((project) => project.id == id);

  String newProjectId() => _newId();

  Future<void> saveProject(Project project) async {
    if (_saving) throw StateError('A save is already in progress');
    if (!canEditCourse(project.courseId)) {
      throw StateError('Cannot edit a Project outside the active Semester');
    }
    final index = _projects.indexWhere((item) => item.id == project.id);
    if (index >= 0 &&
        (_projects[index].courseId != project.courseId ||
            _projects[index].createdAt != project.createdAt)) {
      throw StateError('Project ownership and creation time cannot change');
    }
    final projects = [..._projects];
    if (index < 0) {
      projects.add(project);
    } else {
      projects[index] = project;
    }
    await _save({
      ..._data,
      'projects': projects.map((p) => p.toJson()).toList(),
    });
    _projects = List.unmodifiable(projects);
  }

  List<Assignment> assignmentsFor(String courseId) => List.unmodifiable(
    ((_data['assignments'] as List?) ?? [])
        .map((value) => Assignment.fromJson(value as Map<String, dynamic>))
        .where((assignment) => assignment.courseId == courseId),
  );

  Assignment assignment(String id) =>
      assignments.firstWhere((assignment) => assignment.id == id);

  List<Assignment> get assignments => List.unmodifiable(
    ((_data['assignments'] as List?) ?? []).map(
      (value) => Assignment.fromJson(value as Map<String, dynamic>),
    ),
  );

  String newAssignmentId() => _newId();

  Future<void> saveAssignment(Assignment assignment) async {
    if (_saving) throw StateError('A save is already in progress');
    if (!canEditCourse(assignment.courseId)) {
      throw StateError('Cannot edit an Assignment outside the active Semester');
    }
    final updated = [...assignments];
    final index = updated.indexWhere((item) => item.id == assignment.id);
    if (index < 0) {
      updated.add(assignment);
    } else {
      if (updated[index].courseId != assignment.courseId) {
        throw StateError('Cannot move an Assignment to another Course');
      }
      updated[index] = assignment;
    }
    await _save({
      ..._data,
      'assignments': updated.map((a) => a.toJson()).toList(),
    });
  }

  Future<Course> saveCourse({
    String? id,
    required String title,
    required String code,
    required String instructor,
    required int credits,
    required String colorHex,
    String defaultRoom = '',
  }) async {
    if (_saving || activeSemester == null) {
      throw StateError('An active Semester and idle store are required');
    }
    final original = id == null ? null : course(id);
    if (original != null && original.semesterId != activeSemester!.id) {
      throw StateError('Cannot edit a Course outside the active Semester');
    }
    final updatedCourse = Course(
      id: original?.id ?? _newId(),
      semesterId: original?.semesterId ?? activeSemester!.id,
      title: title,
      code: code,
      instructor: instructor,
      credits: credits,
      colorHex: colorHex,
      defaultRoom: defaultRoom,
      createdAt: original?.createdAt ?? DateTime.now().toUtc(),
    );
    final courses = [
      for (final existing in _courses)
        if (existing.id == id) updatedCourse else existing,
      if (id == null) updatedCourse,
    ];
    final semesters = _deriveCredits(_semesters, courses);
    await _save({
      ..._data,
      'courses': courses.map((c) => c.toJson()).toList(),
      'semesters': semesters.map((s) => s.toJson()).toList(),
    });
    _courses = List.unmodifiable(courses);
    _semesters = List.unmodifiable(semesters);
    return updatedCourse;
  }

  static String _newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  List<Event> get events => List.unmodifiable(
    ((_data['events'] as List?) ?? []).map(
      (value) => Event.fromJson(value as Map<String, dynamic>),
    ),
  );

  Future<void> saveEvent(Event event) async {
    if (_saving) throw StateError('A save is already in progress');
    final updated = [...events];
    final index = updated.indexWhere((item) => item.id == event.id);
    if (index < 0) {
      updated.add(event);
    } else {
      updated[index] = event;
    }
    await _save({..._data, 'events': updated.map((e) => e.toJson()).toList()});
  }

  int get courseCount => _courses.length;

  Future<int> storageBytes() async {
    final stat = await _file.stat();
    return stat.type == FileSystemEntityType.file ? stat.size : 0;
  }

  String backupJson(DateTime exportedAt) {
    final data = _data;
    final preferences = data['settings'] as Map<String, dynamic>;
    // Allowlist portable preferences so device protection stays device-local.
    return const JsonEncoder.withIndent('  ').convert({
      'version': _backupVersion,
      'application': _backupApplication,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'onboardingCompleted': !needsOnboarding,
      'settings': {
        for (final key in _portableSettings)
          if (preferences.containsKey(key)) key: preferences[key],
      },
      'profile': StudentProfile.fromJson(
        data['profile'] as Map<String, dynamic>? ?? {},
      ).toJson(),
      for (final key in _backupCollections) key: data[key] ?? [],
    });
  }

  Future<ValidatedBackup> validateBackup(List<int> bytes) async {
    try {
      final backup = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      if (backup['version'] is! int ||
          backup['version'] != _backupVersion ||
          backup['application'] != _backupApplication) {
        throw const FormatException('Unsupported backup format');
      }
      _validateBackupDate(backup['exportedAt']);
      final settings = backup['settings'] as Map<String, dynamic>;
      final weekStart = settings['weekStart'] as int?;
      if (!['fa', 'en'].contains(settings['locale']) ||
          !['light', 'dark', 'system'].contains(settings['theme']) ||
          (weekStart != null && (weekStart < 1 || weekStart > 7))) {
        throw const FormatException('Invalid backup preferences');
      }
      final defaultMinutes = settings['reminderDefault'] as int?;
      if (defaultMinutes != null && defaultMinutes < reminderOff) {
        throw const FormatException('Invalid default Reminder timing');
      }
      final profile = StudentProfile.fromJson(
        backup['profile'] as Map<String, dynamic>,
      );
      final portable = <String, dynamic>{
        'version': 1,
        'onboardingCompleted': backup['onboardingCompleted'] as bool,
        'settings': {
          for (final key in _portableSettings)
            if (settings.containsKey(key)) key: settings[key],
        },
        'profile': profile.toJson(),
        for (final key in _backupCollections) key: backup[key] as List,
      };
      final snapshot = _read(_file, portable);
      _validateBackupDates(portable);
      for (final assignment in snapshot.assignments) {
        var previous = assignment.deadline;
        for (final extension in assignment.extensions) {
          if (!extension.deadline.isAfter(previous)) {
            throw const FormatException('Invalid deadline extension history');
          }
          previous = extension.deadline;
        }
      }
      final overrides = settings['reminderOverrides'] as Map<String, dynamic>?;
      if (overrides != null) {
        final keys =
            activitySources(
                  snapshot,
                  snapshot._courses.map((course) => course.id).toSet(),
                )
                .where((source) => source.type != ActivityType.event)
                .map(activityKey)
                .toSet();
        for (final entry in overrides.entries) {
          final minutes = entry.value;
          if (minutes is! int ||
              minutes < reminderOff ||
              !keys.contains(entry.key)) {
            throw const FormatException('Invalid Reminder override');
          }
        }
      }
      if (profile.image case final image?) await _validateBackupImage(image);
      for (final event in snapshot.events) {
        if (event.poster case final poster?) {
          await _validateBackupImage(base64Decode(poster));
        }
      }
      // Re-serialize the known record fields before accepting an external file.
      portable.addAll({
        'semesters': snapshot._semesters.map((item) => item.toJson()).toList(),
        'courses': snapshot._courses.map((item) => item.toJson()).toList(),
        'timetableSessions': snapshot.timetableSessions
            .map((item) => item.toJson())
            .toList(),
        'assignments': snapshot.assignments
            .map((item) => item.toJson())
            .toList(),
        'projects': snapshot._projects.map((item) => item.toJson()).toList(),
        'assessments': snapshot.assessments
            .map((item) => item.toJson())
            .toList(),
        'events': snapshot.events.map((item) => item.toJson()).toList(),
      });
      return ValidatedBackup._(snapshot);
    } on TypeError {
      throw const FormatException('Invalid backup fields');
    } on ArgumentError {
      throw const FormatException('Invalid backup values');
    }
  }

  static void _validateBackupDates(Map<String, dynamic> data) {
    const dateFields = {
      'semesters': ['startDate', 'endDate', 'createdAt'],
      'courses': ['createdAt'],
      'assignments': ['createdAt', 'deadline'],
      'projects': ['createdAt'],
      'assessments': ['scheduledAt'],
      'events': ['dateTime'],
    };
    for (final entry in dateFields.entries) {
      for (final record in data[entry.key] as List) {
        for (final field in entry.value) {
          _validateBackupDate(record[field]);
        }
        for (final nested in const ['extensions', 'phases']) {
          if (record[nested] is List) {
            for (final item in record[nested] as List) {
              _validateBackupDate(item['deadline']);
            }
          }
        }
      }
    }
  }

  static final _isoDateTime = RegExp(
    r'^([+-]?\d{4,6})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2}):(\d{2})'
    r'(?:[.,]\d+)?(?:Z|[+-](?:[01]\d|2[0-3]):?[0-5]\d)?$',
  );

  static void _validateBackupDate(Object? value) {
    final match = _isoDateTime.firstMatch(value as String);
    if (match == null || DateTime.tryParse(value) == null) {
      throw const FormatException('Invalid backup date');
    }
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    if (month < 1 ||
        month > 12 ||
        day < 1 ||
        day > DateTime.utc(year, month + 1, 0).day ||
        int.parse(match[4]!) > 23 ||
        int.parse(match[5]!) > 59 ||
        int.parse(match[6]!) > 59) {
      throw const FormatException('Invalid backup date');
    }
  }

  static Future<void> _validateBackupImage(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1);
      try {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
    } on Exception {
      throw const FormatException('Invalid backup image');
    }
  }

  Future<void> restoreBackup(ValidatedBackup backup) async {
    if (_saving) throw StateError('A save is already in progress');
    final snapshot = backup._snapshot;
    await _save(snapshot._data);
    _semesters = snapshot._semesters;
    _courses = snapshot._courses;
    _projects = snapshot._projects;
    _profile = snapshot._profile;
  }

  String newEventId() => _newId();

  List<Semester> get semesters => _semesters;
  Map<String, dynamic> get settings =>
      Map.unmodifiable(_data['settings'] as Map<String, dynamic>);
  int get weekStart => settings['weekStart'] as int? ?? DateTime.saturday;
  // Stores from before onboarding was introduced are already in use.
  bool get needsOnboarding => _data['onboardingCompleted'] == false;

  Future<void> completeOnboarding({String? locale, String? theme}) {
    return _updatePreferences(
      locale: locale,
      theme: theme,
      onboardingCompleted: true,
    );
  }

  Semester? get activeSemester =>
      _semesters.where((s) => !s.isArchived).firstOrNull;

  StudentProfile get profile => _profile;

  Future<void> updateProfile(StudentProfile profile) async {
    if (_saving) throw StateError('A save is already in progress');
    await _save({..._data, 'profile': profile.toJson()});
    _profile = profile;
  }

  Future<void> updatePreferences({
    String? locale,
    String? theme,
    int? weekStart,
  }) => _updatePreferences(locale: locale, theme: theme, weekStart: weekStart);

  Future<void> _updatePreferences({
    String? locale,
    String? theme,
    int? weekStart,
    bool? onboardingCompleted,
  }) async {
    if (locale != null && !['fa', 'en'].contains(locale) ||
        theme != null && !['light', 'dark', 'system'].contains(theme) ||
        weekStart != null && (weekStart < 1 || weekStart > 7)) {
      throw ArgumentError('Invalid appearance preference');
    }
    if (_saving) throw StateError('A save is already in progress');
    final data = {
      ..._data,
      'onboardingCompleted': ?onboardingCompleted,
      'settings': {
        ...settings,
        'locale': ?locale,
        'theme': ?theme,
        'weekStart': ?weekStart,
      },
    };
    await _save(data);
  }

  Future<void> _save(Map<String, dynamic> data) async {
    _saving = true;
    final pending = File('${_file.path}.pending');
    try {
      await _file.parent.create(recursive: true);
      await pending.writeAsString(jsonEncode(data), flush: true);
      await pending.rename(_file.path);
      _data = data;
      // Let save callers update their cached records before publishing.
      if (_changes.hasListener) Timer.run(() => _changes.add(null));
    } on FileSystemException {
      try {
        if (await pending.exists()) await pending.delete();
      } on FileSystemException {
        // Keep the original write or rename failure for the caller.
      }
      rethrow;
    } finally {
      _saving = false;
    }
  }

  Future<Semester> createSemester({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    String? archiveSemesterId,
  }) async {
    if (_saving || activeSemester?.id != archiveSemesterId) {
      throw StateError('Only one active Semester is allowed');
    }
    final semester = Semester(
      id: _newId(),
      title: title,
      startDate: startDate,
      endDate: endDate,
      createdAt: DateTime.now().toUtc(),
    );
    final updated = [
      for (final existing in _semesters)
        if (existing.id == archiveSemesterId) existing.archive() else existing,
      semester,
    ];
    final data = {
      ..._data,
      'semesters': updated.map((s) => s.toJson()).toList(),
    };
    await _save(data);
    _semesters = List.unmodifiable(updated);
    return semester;
  }
}
