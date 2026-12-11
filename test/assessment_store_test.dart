import 'dart:io';

import 'package:campus_life/models/assessment.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  late SemesterStore store;
  late String courseId;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-assessment-');
    file = File('${directory.path}/data.json');
    store = await SemesterStore.open(file);
    await store.createSemester(
      title: 'Autumn',
      startDate: DateTime.utc(2026, 9),
      endDate: DateTime.utc(2027, 1),
    );
    final course = await store.saveCourse(
      title: 'Physics',
      code: 'PH101',
      instructor: 'Dr Ada',
      credits: 3,
      colorHex: '#123456',
    );
    courseId = course.id;
  });
  tearDown(() => directory.delete(recursive: true));

  Assessment assessment(String id, AssessmentType type, int preparation) =>
      Assessment(
        id: id,
        courseId: courseId,
        title: 'Optics',
        type: type,
        scheduledAt: DateTime(2026, 10, 4, 14, 30),
        location: 'Hall A',
        seat: '12',
        topics: 'Lenses',
        notes: 'Bring calculator',
        preparation: preparation,
      );

  test(
    'all three Assessment types persist with Course ownership and details',
    () async {
      for (final type in AssessmentType.values) {
        await store.saveAssessment(assessment(type.name, type, 25));
      }
      store = await SemesterStore.open(file);
      final records = store.assessmentsFor(courseId);
      expect(records.map((a) => a.type).toSet(), AssessmentType.values.toSet());
      expect(
        records.every(
          (a) =>
              a.title == 'Optics' &&
              a.location == 'Hall A' &&
              a.seat == '12' &&
              a.topics == 'Lenses' &&
              a.notes == 'Bring calculator' &&
              a.preparation == 25,
        ),
        isTrue,
      );
      expect(records.every((a) => a.scheduledAt.hour == 14), isTrue);
    },
  );

  test(
    'editing preparation updates same Assessment and survives reload',
    () async {
      await store.saveAssessment(assessment('a', AssessmentType.quiz, 0));
      await store.saveAssessment(assessment('a', AssessmentType.quiz, 100));
      store = await SemesterStore.open(file);
      expect(store.assessmentsFor(courseId), hasLength(1));
      expect(store.assessment('a').preparation, 100);
    },
  );

  test('preparation outside 0–100 is rejected', () {
    expect(
      () => assessment('a', AssessmentType.midterm, -1),
      throwsArgumentError,
    );
    expect(
      () => assessment('a', AssessmentType.midterm, 101),
      throwsArgumentError,
    );
  });
}
