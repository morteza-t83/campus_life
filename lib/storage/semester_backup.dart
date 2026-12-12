part of 'semester_store.dart';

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
  ValidatedBackup._(SemesterStore snapshot)
    : _data = snapshot._data,
      _semesters = snapshot._semesters,
      _courses = snapshot._courses,
      _projects = snapshot._projects,
      _profile = snapshot._profile;

  final Map<String, dynamic> _data;
  final List<Semester> _semesters;
  final List<Course> _courses;
  final List<Project> _projects;
  final StudentProfile _profile;
}

abstract final class _SemesterBackup {
  static String encode(SemesterStore store, DateTime exportedAt) {
    final data = store._data;
    final preferences = data['settings'] as Map<String, dynamic>;
    // Allowlist portable preferences so device protection stays device-local.
    return const JsonEncoder.withIndent('  ').convert({
      'version': _backupVersion,
      'application': _backupApplication,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'onboardingCompleted': !store.needsOnboarding,
      'settings': {
        for (final key in _portableSettings)
          if (preferences.containsKey(key)) key: preferences[key],
      },
      'profile': StudentProfile.fromJson(
        data['profile'] as Map<String, dynamic>? ?? {},
      ).toJson(),
      for (final key in _backupCollections)
        key: switch (key) {
          'events' => store.events.map((item) => item.toJson()).toList(),
          'assessments' =>
            store.assessments.map((item) => item.toJson()).toList(),
          _ => data[key] ?? [],
        },
    });
  }

  static Future<ValidatedBackup> validate(File file, List<int> bytes) async {
    try {
      final backup = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      if (backup['version'] is! int ||
          backup['version'] != _backupVersion ||
          backup['application'] != _backupApplication) {
        throw const FormatException('Unsupported backup format');
      }
      validateBackupDate(backup['exportedAt']);
      final settings = backup['settings'] as Map<String, dynamic>;
      final weekStart = settings['weekStart'] as int?;
      if (!['fa', 'en'].contains(settings['locale']) ||
          !['light', 'dark', 'system'].contains(settings['theme']) ||
          (weekStart != null && (weekStart < 1 || weekStart > 7))) {
        throw const FormatException('Invalid backup preferences');
      }
      final defaultMinutes = settings['reminderDefault'] as int?;
      validateBackupReminder(defaultMinutes);
      final portable = <String, dynamic>{
        'version': 1,
        'onboardingCompleted': backup['onboardingCompleted'] as bool,
        'settings': {
          for (final key in _portableSettings)
            if (settings.containsKey(key)) key: settings[key],
        },
        'profile': backup['profile'] as Map<String, dynamic>,
        for (final key in _backupCollections) key: backup[key] as List,
      };
      final snapshot = SemesterStore._read(file, portable);
      validateBackupDates(portable);
      final assignments = snapshot.assignments;
      final events = snapshot.events;
      for (final assignment in assignments) {
        var previous = assignment.deadline;
        for (final extension in assignment.extensions) {
          if (!extension.deadline.isAfter(previous)) {
            throw const FormatException('Invalid deadline extension history');
          }
          previous = extension.deadline;
        }
      }
      final overrides =
          settings['reminderOverrides'] as Map<String, dynamic>? ?? {};
      final sources = {
        for (final source in activitySources(
          snapshot,
          snapshot._courses.map((course) => course.id).toSet(),
        ))
          activityKey(source): source,
      };
      for (final key in overrides.keys) {
        final source = sources[key];
        if (source == null || source.type == ActivityType.event) {
          throw const FormatException('Invalid Reminder override');
        }
      }
      for (final entry in sources.entries) {
        final source = entry.value;
        final minutes = overrides.containsKey(entry.key)
            ? overrides[entry.key] as int
            : source.reminderMinutes ?? defaultMinutes;
        validateBackupReminder(minutes, source.date);
      }
      if (snapshot.profile.image case final image?) {
        await validateBackupImage(image);
      }
      for (final event in events) {
        if (event.poster case final poster?) {
          await validateBackupImage(base64Decode(poster));
        }
      }
      // Re-serialize the known record fields before accepting an external file.
      portable.addAll({
        'profile': snapshot.profile.toJson(),
        'semesters': snapshot._semesters.map((item) => item.toJson()).toList(),
        'courses': snapshot._courses.map((item) => item.toJson()).toList(),
        'timetableSessions': snapshot.timetableSessions
            .map((item) => item.toJson())
            .toList(),
        'assignments': assignments.map((item) => item.toJson()).toList(),
        'projects': snapshot._projects.map((item) => item.toJson()).toList(),
        'assessments': snapshot.assessments
            .map((item) => item.toJson())
            .toList(),
        'events': events.map((item) => item.toJson()).toList(),
      });
      return ValidatedBackup._(snapshot);
    } on TypeError {
      throw const FormatException('Invalid backup fields');
    } on ArgumentError {
      throw const FormatException('Invalid backup values');
    }
  }
}
