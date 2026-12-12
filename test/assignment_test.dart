import 'dart:io';

import 'package:campus_life/models/assignment.dart';
import 'package:campus_life/forms/assignment_form.dart';
import 'package:campus_life/localization/assignment_copy.dart';
import 'package:campus_life/localization/course_copy.dart';
import 'package:campus_life/screens/courses/course_details.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'support/pump_until.dart';

void main() {
  for (final (language, title) in [('fa', 'ساخت کار'), ('en', 'Create Task')]) {
    testWidgets('task creation modal uses the $language task labels', (
      tester,
    ) async {
      final (store, course) = (await tester.runAsync(() async {
        final directory = await Directory.systemTemp.createTemp();
        addTearDown(() => directory.delete(recursive: true));
        final store = await SemesterStore.open(
          File('${directory.path}/data.json'),
        );
        await store.createSemester(
          title: 'Autumn',
          startDate: DateTime(2026, 9),
          endDate: DateTime(2027, 1),
        );
        final course = await store.saveCourse(
          title: 'Math',
          code: 'M1',
          instructor: 'Teacher',
          credits: 3,
          colorHex: '#2563EB',
        );
        return (store, course);
      }))!;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          supportedLocales: const [Locale('fa'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: AssignmentForm(
            store: store,
            courseId: course.id,
            copy: AssignmentCopy(language == 'fa'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final add = find.byKey(const ValueKey('add-assignment-item'));
      await tester.scrollUntilVisible(
        add,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(add);
      await tester.pumpAndSettle();
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect((dialog.title! as Text).data, title);
      await tester.enterText(
        find.byKey(const ValueKey('assignment-item-title')),
        'Review notes',
      );
      await tester.tap(find.widgetWithText(TextButton, title));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Review notes'), findsOneWidget);
    });
  }

  test('progress and completion remain independent across deadlines', () {
    final deadline = DateTime.utc(2026, 12, 10, 12);
    final assignment = Assignment(
      id: 'a',
      courseId: 'c',
      title: 'Homework',
      description: '',
      createdAt: DateTime.utc(2026, 12),
      deadline: deadline,
      questionCount: 1,
      items: const [AssignmentItem(id: 'i', title: 'Question')],
    );
    expect(assignment.statusAt(deadline), AssignmentStatus.notStarted);
    final checked = assignment.copyWith(
      items: [assignment.items.single.copyWith(checked: true)],
    );
    expect(checked.progress, 1);
    expect(checked.statusAt(deadline), AssignmentStatus.inProgress);
    expect(
      checked.statusAt(deadline.add(const Duration(microseconds: 1))),
      AssignmentStatus.overdue,
    );
    final complete = checked.copyWith(isCompleted: true);
    expect(
      complete.statusAt(deadline.add(const Duration(days: 1))),
      AssignmentStatus.completed,
    );
    final reopened = complete.copyWith(isCompleted: false);
    expect(reopened.progress, 1);
    expect(
      reopened.statusAt(deadline.add(const Duration(days: 1))),
      AssignmentStatus.overdue,
    );
  });

  test(
    'Assignment and checklist survive store reload with Course ownership',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'campus-life-07-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/data.json');
      final store = await SemesterStore.open(file);
      await store.createSemester(
        title: 'Autumn',
        startDate: DateTime.utc(2026, 9),
        endDate: DateTime.utc(2027, 1),
      );
      final course = await store.saveCourse(
        title: 'Math',
        code: 'M1',
        instructor: 'Teacher',
        credits: 3,
        colorHex: '#2563EB',
      );
      final assignment = Assignment(
        id: store.newAssignmentId(),
        courseId: course.id,
        title: 'Homework',
        description: 'Read',
        createdAt: DateTime.utc(2026, 12),
        deadline: DateTime.utc(2026, 12, 20),
        questionCount: 2,
        items: const [AssignmentItem(id: 'one', title: 'Q1', checked: true)],
      );
      await store.saveAssignment(assignment);
      final reloaded = await SemesterStore.open(file);
      expect(reloaded.assignmentsFor(course.id).single.progress, 1);
      expect(reloaded.assignmentsFor(course.id).single.isCompleted, false);
      final first = assignment.deadline.add(const Duration(days: 2));
      final second = first.add(const Duration(days: 1));
      await reloaded.saveAssignment(
        reloaded
            .assignment(assignment.id)
            .extendDeadline(first, reason: 'Agreed with instructor')
            .extendDeadline(second),
      );
      final extended = (await SemesterStore.open(file))
          .assignment(assignment.id);
      expect(extended.deadline, assignment.deadline);
      expect(extended.effectiveDeadline, second);
      expect(extended.extensions.map((entry) => entry.deadline), [
        first,
        second,
      ]);
      expect(extended.extensions.map((entry) => entry.reason), [
        'Agreed with instructor',
        null,
      ]);
      expect(extended.statusAt(second), AssignmentStatus.extended);
      expect(
        extended.statusAt(second.add(const Duration(microseconds: 1))),
        AssignmentStatus.overdue,
      );
      await reloaded.saveAssignment(
        reloaded.assignment(assignment.id).copyWith(isCompleted: true),
      );
      expect(
        (await SemesterStore.open(file)).assignment(assignment.id).isCompleted,
        true,
      );
    },
  );

  testWidgets('last checklist item offers deferral', (tester) async {
    final (store, assignment) = (await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp(
        'campus-life-07-modal-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = await SemesterStore.open(
        File('${directory.path}/data.json'),
      );
      await store.createSemester(
        title: 'Autumn',
        startDate: DateTime.utc(2026, 9),
        endDate: DateTime.utc(2027, 1),
      );
      final course = await store.saveCourse(
        title: 'Math',
        code: 'M1',
        instructor: 'Teacher',
        credits: 3,
        colorHex: '#2563EB',
      );
      final assignment = Assignment(
        id: store.newAssignmentId(),
        courseId: course.id,
        title: 'Homework',
        description: '',
        createdAt: DateTime.utc(2026, 12),
        deadline: DateTime.utc(2026, 12, 20),
        questionCount: 1,
        items: const [],
      );
      await store.saveAssignment(assignment);
      return (store, assignment);
    }))!;
    await tester.pumpWidget(
      MaterialApp(
        home: CourseDetails(
          store: store,
          courseId: assignment.courseId,
          copy: const CourseCopy(false),
        ),
      ),
    );
    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    final summary = find.byKey(ValueKey('assignment-${assignment.id}'));
    await tester.tap(summary);
    await tester.pumpAndSettle();
    Future<void> tapAndPersist(Finder target, bool Function() persisted) async {
      await tester.runAsync(() async {
        await tester.tap(target);
        for (var attempt = 0; attempt < 200 && !persisted(); attempt++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      expect(persisted(), isTrue);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const ValueKey('edit-assignment')));
    await tester.pumpAndSettle();
    final saveAssignment = find.byKey(const ValueKey('save-assignment'));
    await tester.scrollUntilVisible(
      saveAssignment,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tapAndPersist(
      saveAssignment,
      () => store.assignment(assignment.id).items.isNotEmpty,
    );
    final item = store.assignment(assignment.id).items.single;
    expect(item.title, 'Question 1');
    final checkbox = find.byKey(ValueKey('assignment-item-${item.id}'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Question checklist (0 of 1)'), findsOneWidget);
    expect(
      find.descendant(of: checkbox, matching: find.byIcon(Icons.close)),
      findsOneWidget,
    );
    await tapAndPersist(
      checkbox,
      () => store.assignment(assignment.id).progress == 1,
    );
    expect(find.byKey(const ValueKey('defer-assignment')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('defer-assignment')));
    await tester.pumpAndSettle();
    expect(find.text('Question checklist (1 of 1)'), findsOneWidget);
    expect(
      find.descendant(of: checkbox, matching: find.byIcon(Icons.task_alt)),
      findsOneWidget,
    );
    expect(store.assignment(assignment.id).progress, 1);
    expect(store.assignment(assignment.id).isCompleted, false);
    await pumpUntil(
      tester,
      () => tester.widget<ListTile>(summary).onTap != null,
      reason: 'Deferring completion unlocks the Assignment row.',
    );
    await tester.tap(summary);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('toggle-assignment-completion')),
    );
    await tester.pumpAndSettle();
    await tapAndPersist(
      find.byKey(const ValueKey('toggle-assignment-completion')),
      () => store.assignment(assignment.id).isCompleted,
    );
    expect(store.assignment(assignment.id).isCompleted, true);
    await tapAndPersist(
      find.byKey(const ValueKey('toggle-assignment-completion')),
      () => !store.assignment(assignment.id).isCompleted,
    );
    expect(store.assignment(assignment.id).isCompleted, false);
    expect(store.assignment(assignment.id).progress, 1);
    await tapAndPersist(
      checkbox,
      () => store.assignment(assignment.id).progress == 0,
    );
    await tapAndPersist(
      checkbox,
      () => store.assignment(assignment.id).progress == 1,
    );
    await tapAndPersist(
      find.byKey(const ValueKey('confirm-assignment')),
      () => store.assignment(assignment.id).isCompleted,
    );
    expect(store.assignment(assignment.id).isCompleted, true);
    final extend = find.byKey(const ValueKey('extend-deadline'));
    await tester.ensureVisible(extend);
    await tester.tap(extend);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('extension-reason')),
      'Cancelled reason',
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(store.assignment(assignment.id).extensions, isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final inlineExtend = find.byKey(
      ValueKey('extend-course-assignment-${assignment.id}'),
    );
    await tester.ensureVisible(inlineExtend);
    await tester.tap(inlineExtend);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('extension-date')),
      '2026/12/22',
    );
    final reason = find.byKey(const ValueKey('extension-reason'));
    expect(
      tester.widget<TextFormField>(reason).controller?.text ?? '',
      isEmpty,
    );
    await tester.enterText(reason, 'Agreed with instructor');
    final save = find.byKey(const ValueKey('save-extension'));
    await tester.ensureVisible(save);
    await tapAndPersist(
      save,
      () => store.assignment(assignment.id).extensions.isNotEmpty,
    );
    await tester.ensureVisible(summary);
    await tester.tap(summary);
    await tester.pumpAndSettle();
    expect(find.text('Extension history'), findsOneWidget);
    expect(
      store.assignment(assignment.id).extensions.single.reason,
      'Agreed with instructor',
    );
    expect(
      store.assignment(assignment.id).statusAt(DateTime(2026, 12, 23)),
      AssignmentStatus.completed,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    final updated = tester.widget<ListTile>(summary).subtitle! as Text;
    expect(updated.data, contains('Completed'));
    expect(
      updated.data,
      contains(
        const AssignmentCopy(false)
            .deadlineDateTime(DateTime(2026, 12, 22, 23, 59)),
      ),
    );
  });
}
