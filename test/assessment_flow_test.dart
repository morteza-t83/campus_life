import 'dart:io';

import 'package:campus_life/localization/course_copy.dart';
import 'package:campus_life/models/assessment.dart';
import 'package:campus_life/screens/courses/course_details.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  late SemesterStore store;
  late String courseId;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-assessment-ui-');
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

  Future<void> openDetails(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CourseDetails(
          store: store,
          courseId: courseId,
          copy: const CourseCopy(false),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('course-tab-3')));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    final button = find.byKey(const ValueKey('save-assessment'));
    await tester.scrollUntilVisible(
      button,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.runAsync(() async {
      await tester.tap(button);
    });
    await tester.pump();
    for (
      var attempt = 0;
      attempt < 200 &&
          button.evaluate().isNotEmpty &&
          tester.widget<FilledButton>(button).onPressed == null;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Exams tab opens original Assessment and edit reflects saved details',
    (tester) async {
      await tester.runAsync(
        () => store.saveAssessment(
          Assessment(
            id: 'original',
            courseId: courseId,
            title: 'Optics',
            type: AssessmentType.quiz,
            scheduledAt: DateTime(2026, 10, 4, 14, 30),
            location: 'Hall A',
            preparation: 20,
          ),
        ),
      );
      await openDetails(tester);
      expect(find.text('Optics'), findsOneWidget);
      await tester.tap(find.text('Optics'));
      await tester.pumpAndSettle();
      expect(find.text('Hall A'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('edit-assessment')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('assessment-location')),
        'Hall B',
      );
      final preparation = find.byKey(const ValueKey('assessment-preparation'));
      await tester.scrollUntilVisible(
        preparation,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.enterText(preparation, '100');
      await save(tester);
      expect(find.text('Hall B'), findsOneWidget);
      expect(store.assessment('original').preparation, 100);
      await tester.pageBack();
      await tester.pumpAndSettle();
      final overview = find.byKey(const ValueKey('course-tab-0'));
      await tester.ensureVisible(overview);
      await tester.tap(overview);
      await tester.pumpAndSettle();
      expect(find.text('Optics'), findsOneWidget);
      expect(find.textContaining('Hall B'), findsOneWidget);
      expect(find.textContaining('100%'), findsOneWidget);
    },
  );

  testWidgets('Assessment form blocks invalid preparation', (tester) async {
    await openDetails(tester);
    await tester.tap(find.byKey(const ValueKey('add-assessment')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('assessment-title')),
      'Midterm',
    );
    await tester.tap(find.byTooltip('Date'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('assessment-date')),
      '2026/10/04',
    );
    final selectTime = find.byTooltip('Select time');
    await tester.ensureVisible(selectTime);
    await tester.tap(selectTime);
    await tester.pumpAndSettle();
    final picker = find.byType(TimePickerDialog);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: picker,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), '14');
    await tester.enterText(fields.at(1), '30');
    await tester.tap(find.descendant(of: picker, matching: find.text('OK')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('assessment-location')),
      'Hall A',
    );
    final preparation = find.byKey(const ValueKey('assessment-preparation'));
    await tester.scrollUntilVisible(
      preparation,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(preparation, '101');
    await save(tester);
    expect(find.text('Preparation must be between 0 and 100.'), findsOneWidget);
    expect(store.assessmentsFor(courseId), isEmpty);
    await tester.enterText(preparation, '90');
    await save(tester);
    final reopened = (await tester.runAsync(() => SemesterStore.open(file)))!;
    expect(
      reopened.assessmentsFor(courseId).single.scheduledAt,
      DateTime(2026, 10, 4, 14, 30),
    );
  });
}
