import 'dart:io';
import 'dart:typed_data';

import 'package:campus_life/models/student_profile.dart';
import 'package:campus_life/models/event.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('failed Profile save preserves committed identity and permits retry and image removal', () async {
    final directory = await Directory.systemTemp.createTemp('profile-failure-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/data.json');
    final store = await SemesterStore.open(file);
    await store.updateProfile(
      StudentProfile(name: 'Sara', image: Uint8List.fromList([1])),
    );
    final pending = Directory('${file.path}.pending');
    await pending.create();
    await expectLater(
      store.updateProfile(StudentProfile(name: 'Discard')),
      throwsA(isA<FileSystemException>()),
    );
    expect(store.profile.name, 'Sara');
    expect((await SemesterStore.open(file)).profile.image, [1]);
    await pending.delete();
    await store.updateProfile(StudentProfile(name: 'Updated'));
    final reopened = await SemesterStore.open(file);
    expect(reopened.profile.name, 'Updated');
    expect(reopened.profile.image, isNull);
    expect(reopened.profile.studentNumber, isEmpty);
  });
  test('Profile identity and owned image survive reopening with academic records and preferences', () async {
    final directory = await Directory.systemTemp.createTemp('profile-16-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/data.json');
    final store = await SemesterStore.open(file);
    await store.updatePreferences(locale: 'en');
    final term = await store.createSemester(
      title: 'Autumn',
      startDate: DateTime(2026, 9),
      endDate: DateTime(2027, 1),
    );
    final course = await store.saveCourse(
      title: 'Algorithms',
      code: 'CS101',
      instructor: 'Teacher',
      credits: 3,
      colorHex: '#2563EB',
    );
    await store.updateProfile(
      StudentProfile(
        name: 'Sara',
        fieldOfStudy: 'CS',
        faculty: 'Engineering',
        studentNumber: '123',
        image: Uint8List.fromList([1, 2, 3]),
      ),
    );
    final event = Event(
      id: store.newEventId(),
      title: 'Workshop',
      dateTime: DateTime(2026, 12, 12),
    );
    await store.saveEvent(event);
    final reopened = await SemesterStore.open(file);
    expect(reopened.profile.name, 'Sara');
    expect(reopened.profile.fieldOfStudy, 'CS');
    expect(reopened.profile.faculty, 'Engineering');
    expect(reopened.profile.studentNumber, '123');
    expect(reopened.profile.image, [1, 2, 3]);
    expect(reopened.activeSemester!.id, term.id);
    expect(reopened.activeSemester!.totalCredits, 3);
    expect(reopened.course(course.id).title, 'Algorithms');
    expect(reopened.events.single.id, event.id);
    expect(reopened.settings['locale'], 'en');
  });
}
