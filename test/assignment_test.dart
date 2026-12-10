import 'dart:io';

import 'package:campus_life/models/assignment.dart';
import 'package:campus_life/localization/assignment_copy.dart';
import 'package:campus_life/screens/courses/assignment_details.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
        items: const [AssignmentItem(id: 'one', title: 'Q1')],
      );
      await store.saveAssignment(assignment);
      return (store, assignment);
    }))!;
    await tester.pumpWidget(
      MaterialApp(
        home: AssignmentDetails(
          store: store,
          assignmentId: assignment.id,
          copy: const AssignmentCopy(false),
        ),
      ),
    );
    Future<void> tapAndWait(
      String key, {
      required bool completed,
      required double progress,
    }) async {
      final target = find.byKey(ValueKey(key));
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(target);
        await Future<void>.delayed(Duration.zero);
      });
      for (var attempt = 0; attempt < 250; attempt++) {
        await tester.pump(const Duration(milliseconds: 20));
        final current = store.assignment(assignment.id);
        final toggle = tester.widget<FilledButton>(
          find.byKey(const ValueKey('toggle-assignment-completion')),
        );
        if (current.isCompleted == completed &&
            current.progress == progress &&
            toggle.onPressed != null) {
          await tester.pumpAndSettle();
          return;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      fail('Assignment save did not finish: $key');
    }

    await tapAndWait('assignment-item-one', completed: false, progress: 1);
    expect(find.byKey(const ValueKey('defer-assignment')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('defer-assignment')));
    await tester.pumpAndSettle();
    expect(store.assignment(assignment.id).progress, 1);
    expect(store.assignment(assignment.id).isCompleted, false);
    await tapAndWait(
      'toggle-assignment-completion',
      completed: true,
      progress: 1,
    );
    expect(store.assignment(assignment.id).isCompleted, true);
    await tapAndWait(
      'toggle-assignment-completion',
      completed: false,
      progress: 1,
    );
    expect(store.assignment(assignment.id).isCompleted, false);
    expect(store.assignment(assignment.id).progress, 1);
    await tapAndWait('assignment-item-one', completed: false, progress: 0);
    await tapAndWait('assignment-item-one', completed: false, progress: 1);
    await tapAndWait('confirm-assignment', completed: true, progress: 1);
    expect(store.assignment(assignment.id).isCompleted, true);
  });
}
