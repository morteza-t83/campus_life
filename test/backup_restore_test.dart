import 'dart:convert';
import 'dart:io';

import 'package:campus_life/models/event.dart';
import 'package:campus_life/models/student_profile.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/dashboard_demo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late File local;
  late SemesterStore store;
  late SemesterStore source;
  final now = DateTime.utc(2026, 12, 12);
  const png =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGNgrfgPAAICAX3U6VhSAAAAAElFTkSuQmCC';

  setUp(() async {
    final directory = await Directory.systemTemp.createTemp('campus-restore-');
    addTearDown(() => directory.delete(recursive: true));
    local = File('${directory.path}/local.json');
    store = await SemesterStore.open(local);
    await store.saveEvent(Event(id: 'local', title: 'Local', dateTime: now));
    await store.updateProfile(StudentProfile(name: 'Local student'));
    source = await SemesterStore.open(File('${directory.path}/source.json'));
    await populateDemoSemester(source);
    await source.updateProfile(
      StudentProfile(name: 'Sara', image: base64Decode(png)),
    );
    await source.saveEvent(
      Event(id: 'poster', title: 'Poster', dateTime: now, poster: png),
    );
  });

  test('restore replaces all academic data and media across restart', () async {
    final archived = source.activeSemester!;
    await source.createSemester(
      title: 'New term',
      startDate: DateTime.utc(2027, 2),
      endDate: DateTime.utc(2027, 6),
      archiveSemesterId: archived.id,
    );
    await source.completeOnboarding(locale: 'en', theme: 'dark');
    await source.updatePreferences(weekStart: DateTime.monday);
    await source.updateReminderTiming(
      15,
      sourceKey: 'assignment:demo-assignment',
    );
    final export = source.backupJson(now);
    final backup = await store.validateBackup(utf8.encode(export));
    expect(store.events.single.id, 'local');
    expect((await SemesterStore.open(local)).profile.name, 'Local student');

    await store.restoreBackup(backup);

    expect(store.activeSemester?.title, 'New term');
    expect(store.coursesForSemester(archived.id).single.code, 'CS204');
    expect(store.profile.image, base64Decode(png));
    expect(store.events.map((event) => event.id), ['demo-event', 'poster']);
    final reopened = await SemesterStore.open(local);
    expect(jsonDecode(reopened.backupJson(now)), jsonDecode(export));
  });

  test(
    'malformed, inconsistent and unsupported backups preserve local data',
    () async {
      final before = await local.readAsString();
      await expectLater(store.validateBackup([0xff]), throwsFormatException);
      final mutations = <void Function(Map<String, dynamic>)>[
        (backup) => backup['version'] = 2,
        (backup) => backup['application'] = 'another.app',
        (backup) => backup.remove('events'),
        (backup) => backup['settings']['theme'] = 'unknown',
        (backup) => backup['settings']['weekStart'] = 0,
        (backup) => backup['settings']['reminderDefault'] = 9000000000000000000,
        (backup) =>
            backup['settings']['reminderOverrides'] = {'assignment:missing': 5},
        (backup) => backup['events'].add(backup['events'].first),
        (backup) => backup['events'].first['dateTime'] = '2026-02-30T00:00:00Z',
        (backup) => backup['events'].last['poster'] = 'QUJD',
        (backup) =>
            backup['events'].first['reminderMinutes'] = 9000000000000000000,
        (backup) => backup['assignments'].single['courseId'] = 'missing',
        (backup) =>
            backup['assignments'].single['extensions'].last['deadline'] =
                backup['assignments'].single['deadline'],
        (backup) => backup['timetableSessions'].single['weekday'] = 8,
      ];
      for (final mutate in mutations) {
        final backup =
            jsonDecode(source.backupJson(now)) as Map<String, dynamic>;
        mutate(backup);
        await expectLater(
          store.validateBackup(utf8.encode(jsonEncode(backup))),
          throwsFormatException,
        );
      }
      expect(store.events.single.id, 'local');
      expect(await local.readAsString(), before);
    },
  );

  test(
    'restore keeps Event and Assessment instants from another time zone',
    () async {
      final json = jsonDecode(source.backupJson(now)) as Map<String, dynamic>;
      json['events'].first['dateTime'] = '2027-01-15T10:00:00+03:30';
      json['assessments'].first['scheduledAt'] = '2027-01-15T12:15:00-05:00';
      final backup = await store.validateBackup(utf8.encode(jsonEncode(json)));
      await store.restoreBackup(backup);
      final reopened = await SemesterStore.open(local);
      expect(
        reopened.events.first.dateTime.toUtc(),
        DateTime.utc(2027, 1, 15, 6, 30),
      );
      expect(
        reopened.assessments.first.scheduledAt.toUtc(),
        DateTime.utc(2027, 1, 15, 17, 15),
      );
      final exported =
          jsonDecode(reopened.backupJson(now)) as Map<String, dynamic>;
      expect(exported['events'].first['dateTime'], '2027-01-15T06:30:00.000Z');
      expect(
        exported['assessments'].first['scheduledAt'],
        '2027-01-15T17:15:00.000Z',
      );
    },
  );

  test('staging failure preserves persisted media and allows retry', () async {
    await store.updateProfile(
      StudentProfile(name: 'Local student', image: base64Decode(png)),
    );
    final before = await local.readAsString();
    final pending = await Directory('${local.path}.pending').create();
    final backup = await store.validateBackup(
      utf8.encode(source.backupJson(now)),
    );

    await expectLater(
      store.restoreBackup(backup),
      throwsA(isA<FileSystemException>()),
    );
    expect(store.profile.name, 'Local student');
    expect(store.events.single.id, 'local');
    expect(await local.readAsString(), before);
    expect((await SemesterStore.open(local)).profile.image, base64Decode(png));

    await pending.delete();
    await store.restoreBackup(backup);
    expect(store.profile.name, 'Sara');
  });
}
