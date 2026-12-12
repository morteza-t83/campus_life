import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:campus_life/models/event.dart';
import 'package:campus_life/models/student_profile.dart';
import 'package:campus_life/storage/backup_export.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/dashboard_demo.dart';

void main() {
  test('export preserves archived academic data and portable media', () async {
    final directory = await Directory.systemTemp.createTemp('campus-backup-');
    addTearDown(() => directory.delete(recursive: true));
    final local = File('${directory.path}/local.json');
    final store = await SemesterStore.open(local);
    await populateDemoSemester(store);
    final archived = store.activeSemester!;
    await store.createSemester(
      title: 'Spring',
      startDate: DateTime.utc(2027, 2),
      endDate: DateTime.utc(2027, 6),
      archiveSemesterId: archived.id,
    );
    await store.updateProfile(
      StudentProfile(name: 'Sara', image: Uint8List.fromList([1, 2, 3])),
    );
    await store.saveEvent(
      Event(
        id: 'poster-event',
        title: 'Poster exhibit',
        dateTime: sampleDay,
        poster: 'BAUG',
        reminderMinutes: 45,
      ),
    );
    await store.completeOnboarding(locale: 'en', theme: 'dark');
    await store.updatePreferences(weekStart: DateTime.monday);
    await store.updateReminderTiming(30);
    await store.updateReminderTiming(
      15,
      sourceKey: 'assignment:demo-assignment',
    );
    final raw = jsonDecode(await local.readAsString()) as Map<String, dynamic>;
    raw['pinHash'] = 'private';
    (raw['settings'] as Map<String, dynamic>)['lockEnabled'] = false;
    await local.writeAsString(jsonEncode(raw));
    final reopened = await SemesterStore.open(local);
    final now = DateTime.utc(2026, 12, 12, 10);
    final output = File('${directory.path}/backup.json');

    expect(
      await exportBackup(reopened, now, (name, bytes) async {
        expect(name, 'campus-life-2026-12-12.json');
        await output.writeAsBytes(bytes);
        return true;
      }),
      isTrue,
    );

    final json = await output.readAsString();
    expect(json, contains('\n  "version": 1'));
    final backup = jsonDecode(json) as Map<String, dynamic>;
    expect(backup['application'], 'ir.sharif.mp.s401105764');
    expect(backup['exportedAt'], '2026-12-12T10:00:00.000Z');
    raw.remove('pinHash');
    (raw['settings'] as Map<String, dynamic>).remove('lockEnabled');
    for (final entry in raw.entries) {
      expect(backup[entry.key], entry.value, reason: entry.key);
    }
    expect(backup, isNot(contains('pinHash')));
    expect(backup['settings'], isNot(contains('lockEnabled')));
    final portable = await SemesterStore.open(output);
    expect(portable.profile.image, [1, 2, 3]);
    expect(base64Decode(portable.events.last.poster!), [4, 5, 6]);
    expect(portable.coursesForSemester(archived.id).single.code, 'CS204');
  });

  test('export reports cancellation and propagates save errors', () async {
    final directory = await Directory.systemTemp.createTemp('campus-backup-');
    addTearDown(() => directory.delete(recursive: true));
    final store = await SemesterStore.open(
      File('${directory.path}/local.json'),
    );
    final now = DateTime.utc(2026, 12, 12);
    expect(await exportBackup(store, now, (_, _) async => false), isFalse);
    await expectLater(
      exportBackup(
        store,
        now,
        (_, _) async => throw const FileSystemException(),
      ),
      throwsA(isA<FileSystemException>()),
    );
  });
}
