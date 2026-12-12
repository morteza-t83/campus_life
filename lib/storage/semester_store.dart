import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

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
import 'backup_validation.dart';

part 'semester_activities.dart';
part 'semester_backup.dart';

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
    await _commit({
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
    await _commit({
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
    await _commit({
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
    await _commit({
      ..._data,
      'projects': projects.map((p) => p.toJson()).toList(),
    }, projects: List.unmodifiable(projects));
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
    await _commit({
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
    await _commit(
      {
        ..._data,
        'courses': courses.map((c) => c.toJson()).toList(),
        'semesters': semesters.map((s) => s.toJson()).toList(),
      },
      courses: List.unmodifiable(courses),
      semesters: List.unmodifiable(semesters),
    );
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
    await _commit({
      ..._data,
      'events': updated.map((e) => e.toJson()).toList(),
    });
  }

  int get courseCount => _courses.length;

  Future<int> storageBytes() async {
    final stat = await _file.stat();
    return stat.type == FileSystemEntityType.file ? stat.size : 0;
  }

  String backupJson(DateTime exportedAt) =>
      _SemesterBackup.encode(this, exportedAt);

  Future<ValidatedBackup> validateBackup(List<int> bytes) =>
      _SemesterBackup.validate(_file, bytes);

  Future<void> restoreBackup(ValidatedBackup backup) async {
    if (_saving) throw StateError('A save is already in progress');
    await _commit(
      backup._data,
      semesters: backup._semesters,
      courses: backup._courses,
      projects: backup._projects,
      profile: backup._profile,
    );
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
    await _commit({..._data, 'profile': profile.toJson()}, profile: profile);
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
    await _commit(data);
  }

  Future<void> _commit(
    Map<String, dynamic> data, {
    List<Semester>? semesters,
    List<Course>? courses,
    List<Project>? projects,
    StudentProfile? profile,
  }) async {
    _saving = true;
    final pending = File('${_file.path}.pending');
    try {
      await _file.parent.create(recursive: true);
      await pending.writeAsString(jsonEncode(data), flush: true);
      await pending.rename(_file.path);
      _data = data;
      _semesters = semesters ?? _semesters;
      _courses = courses ?? _courses;
      _projects = projects ?? _projects;
      _profile = profile ?? _profile;
      // Deliver notifications after callers awaiting the save have resumed.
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
    await _commit(data, semesters: List.unmodifiable(updated));
    return semester;
  }
}
