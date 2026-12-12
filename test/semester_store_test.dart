import 'dart:convert';
import 'dart:io';

import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/models/assignment.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-life-04-');
    file = File('${directory.path}/campus-life.json');
  });
  tearDown(() => directory.delete(recursive: true));

  test(
    'a new term preserves an immutable archived Course after reload',
    () async {
      final store = await SemesterStore.open(file);
      final old = await store.createSemester(
        title: 'Fall',
        startDate: DateTime(2026, 9),
        endDate: DateTime(2026, 12),
      );
      final course = await store.saveCourse(
        title: 'Programming',
        code: 'CS1',
        instructor: 'Lee',
        credits: 3,
        colorHex: '#2563EB',
      );
      final assignment = Assignment(
        id: store.newAssignmentId(),
        courseId: course.id,
        title: 'Unfinished work',
        description: '',
        createdAt: DateTime.utc(2026, 9),
        deadline: DateTime.utc(2026, 11),
        questionCount: 1,
        items: const [AssignmentItem(id: '1', title: 'First question')],
      );
      await store.saveAssignment(assignment);
      final next = await store.createSemester(
        title: 'Spring',
        startDate: DateTime(2027, 1),
        endDate: DateTime(2027, 5),
        archiveSemesterId: old.id,
      );
      final reopened = await SemesterStore.open(file);
      expect(reopened.activeSemester?.id, next.id);
      expect(reopened.activeCourses, isEmpty);
      expect(reopened.semesters.first.isArchived, isTrue);
      expect(reopened.semesters.first.totalCredits, 3);
      expect(reopened.coursesForSemester(old.id).single.id, course.id);
      final archivedAssignment = reopened.assignmentsFor(course.id).single;
      expect(archivedAssignment.toJson(), assignment.toJson());
      expect(archivedAssignment.isCompleted, isFalse);
      await expectLater(
        reopened.saveAssignment(archivedAssignment),
        throwsStateError,
      );
      await expectLater(
        reopened.saveCourse(
          id: course.id,
          title: 'Changed',
          code: 'CS1',
          instructor: 'Lee',
          credits: 4,
          colorHex: '#2563EB',
        ),
        throwsStateError,
      );
    },
  );

  test('create, reconstruct, and recover the same active Semester', () async {
    final store = await SemesterStore.open(file);
    expect(store.activeSemester, isNull);
    expect(store.semesters, isEmpty);
    expect(store.settings, {'locale': 'fa', 'theme': 'system'});
    final before = DateTime.now().toUtc();
    final semester = await store.createSemester(
      title: '  Fall 2026  ',
      startDate: DateTime.utc(2026, 9, 23),
      endDate: DateTime.utc(2027, 1, 21),
    );
    final reopened = await SemesterStore.open(file);
    final recovered = reopened.activeSemester!;
    expect(recovered.id, semester.id);
    expect(recovered.id, isNotEmpty);
    expect(recovered.title, 'Fall 2026');
    expect(recovered.startDate, DateTime.utc(2026, 9, 23));
    expect(recovered.endDate, DateTime.utc(2027, 1, 21));
    expect(recovered.createdAt, semester.createdAt);
    expect(recovered.createdAt.isBefore(before), isFalse);
    expect(recovered.isArchived, isFalse);
    expect(recovered.totalCredits, 0);
    expect(recovered.gpa, isNull);
    expect(reopened.settings, store.settings);
    await expectLater(
      reopened.createSemester(
        title: 'Second term',
        startDate: DateTime.utc(2027),
        endDate: DateTime.utc(2027, 5),
      ),
      throwsStateError,
    );
    expect((await SemesterStore.open(file)).semesters, hasLength(1));
  });

  test(
    'creation retains existing settings, history, credits and supplied GPA',
    () async {
      await file.writeAsString(
        jsonEncode({
          'version': 1,
          'settings': {
            'locale': 'en',
            'theme': 'dark',
            'weekStart': 'saturday',
            'notifications': {'enabled': false},
          },
          'profile': {'name': 'Existing student'},
          'semesters': [
            {
              'id': 'historical-term',
              'title': 'Spring 2026',
              'startDate': '2026-02-01T00:00:00.000Z',
              'endDate': '2026-06-30T00:00:00.000Z',
              'createdAt': '2026-01-20T08:30:00.000Z',
              'isArchived': true,
              'totalCredits': 18,
              'gpa': 17.5,
            },
          ],
        }),
      );
      final store = await SemesterStore.open(file);
      final originalSettings = store.settings;
      await store.createSemester(
        title: 'Fall',
        startDate: DateTime.utc(2026, 9),
        endDate: DateTime.utc(2027, 1),
      );
      final reopened = await SemesterStore.open(file);
      expect(reopened.settings, originalSettings);
      expect(reopened.semesters, hasLength(2));
      final historical = reopened.semesters.first;
      expect(historical.id, 'historical-term');
      expect(historical.title, 'Spring 2026');
      expect(historical.isArchived, isTrue);
      expect(historical.startDate, DateTime.utc(2026, 2));
      expect(historical.endDate, DateTime.utc(2026, 6, 30));
      expect(historical.createdAt, DateTime.utc(2026, 1, 20, 8, 30));
      expect(historical.totalCredits, 18);
      expect(historical.gpa, 17.5);
      expect(reopened.activeSemester!.totalCredits, 0);
      expect(reopened.activeSemester!.gpa, isNull);
      expect((jsonDecode(await file.readAsString()) as Map)['profile'], {
        'name': 'Existing student',
      });
    },
  );

  test('invalid input writes nothing and a same-day term is valid', () async {
    final store = await SemesterStore.open(file);
    for (final title in ['', '   ']) {
      await expectLater(
        store.createSemester(
          title: title,
          startDate: DateTime.utc(2026),
          endDate: DateTime.utc(2027),
        ),
        throwsArgumentError,
      );
    }
    await expectLater(
      store.createSemester(
        title: 'Fall',
        startDate: DateTime.utc(2027),
        endDate: DateTime.utc(2026),
      ),
      throwsArgumentError,
    );
    expect(store.activeSemester, isNull);
    expect(await file.exists(), isFalse);
    await store.createSemester(
      title: 'One day',
      startDate: DateTime.utc(2026),
      endDate: DateTime.utc(2026),
    );
    expect((await SemesterStore.open(file)).activeSemester!.title, 'One day');
  });

  test(
    'overlapping creation requests cannot create a second active Semester',
    () async {
      final store = await SemesterStore.open(file);
      final first = store.createSemester(
        title: 'First',
        startDate: DateTime.utc(2026),
        endDate: DateTime.utc(2027),
      );
      await expectLater(
        store.createSemester(
          title: 'Second',
          startDate: DateTime.utc(2026),
          endDate: DateTime.utc(2027),
        ),
        throwsStateError,
      );
      await first;
      expect((await SemesterStore.open(file)).semesters, hasLength(1));
    },
  );

  test('failed disk write leaves state unchanged and permits retry', () async {
    final blocker = File('${directory.path}/blocked');
    final store = await SemesterStore.open(File('${blocker.path}/data.json'));
    await blocker.writeAsString('not a directory');
    await expectLater(
      store.createSemester(
        title: 'Fall',
        startDate: DateTime.utc(2026),
        endDate: DateTime.utc(2027),
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(store.activeSemester, isNull);
    await blocker.delete();
    await store.createSemester(
      title: 'Fall',
      startDate: DateTime.utc(2026),
      endDate: DateTime.utc(2027),
    );
    expect(
      (await SemesterStore.open(File('${blocker.path}/data.json')))
          .activeSemester!
          .title,
      'Fall',
    );
  });

  test('unreadable data is never replaced with an empty store', () async {
    for (final content in [
      '{broken',
      '{"version":99,"settings":{},"semesters":[]}',
    ]) {
      await file.writeAsString(content);
      await expectLater(
        SemesterStore.open(file),
        throwsA(isA<FormatException>()),
      );
      expect(await file.readAsString(), content);
    }
  });

  test('Jalali and Gregorian validation uses real calendar days', () {
    const fa = SemesterCopy(true);
    const en = SemesterCopy(false);
    expect(fa.parseDate('۱۴۰۵/۰۷/۰۱'), DateTime.utc(2026, 9, 23));
    expect(fa.parseDate('١٤٠٥/٠٧/٠١'), DateTime.utc(2026, 9, 23));
    expect(fa.date(DateTime.utc(2026, 9, 23)), '۱۴۰۵/۰۷/۰۱');
    expect(en.date(DateTime.utc(2026, 9, 23)), '2026/09/23');
    expect(en.parseDate('2024/02/29'), DateTime.utc(2024, 2, 29));
    for (final invalid in [
      '2026/02/29',
      '2026/02/30',
      '2026/13/01',
      '2026/00/01',
      '2026/01/00',
      '2026-09-23',
      '',
    ]) {
      expect(en.parseDate(invalid), isNull, reason: invalid);
    }
    expect(fa.parseDate('۱۴۰۵/۱۲/۳۰'), isNull);
    expect(fa.parseDate('۱۴۰۵/۰۷/۳۱'), isNull);
    expect(fa.parseDate('۱۴۰۳/۱۲/۳۰'), isNotNull);
  });
}
