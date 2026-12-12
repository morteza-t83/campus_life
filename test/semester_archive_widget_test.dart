import 'dart:io';

import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/screens/semester_screen.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('cancelling preserves the active term and history blocks edits', (
    tester,
  ) async {
    final store = (await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp(
        'campus-life-18-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = await SemesterStore.open(
        File('${directory.path}/data.json'),
      );
      await store.createSemester(
        title: 'Fall',
        startDate: DateTime(2026, 9),
        endDate: DateTime(2026, 12),
      );
      await store.saveCourse(
        title: 'Programming',
        code: 'CS1',
        instructor: 'Lee',
        credits: 3,
        colorHex: '#2563EB',
      );
      return store;
    }))!;

    await tester.pumpWidget(
      MaterialApp(
        home: SemesterScreen(store: store, copy: const SemesterCopy(false)),
      ),
    );
    await tester.tap(find.text('End Semester'));
    await tester.pumpAndSettle();
    expect(find.text('Archive and start'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.activeSemester?.title, 'Fall');

    await tester.tap(find.text('End Semester'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive and start'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Spring');
    await tester.enterText(fields.at(1), '2027/01/01');
    await tester.enterText(fields.at(2), '2027/05/01');
    final save = find.widgetWithText(
      FilledButton,
      const SemesterCopy(false).add,
    );
    await tester.ensureVisible(save);
    await tester.runAsync(() async {
      await tester.tap(save);
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (store.activeSemester?.title != 'Spring' &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(store.activeSemester?.title, 'Spring');
    await tester.tap(find.text('Fall'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Programming'));
    await tester.pumpAndSettle();
    expect(find.text('Programming'), findsOneWidget);
    expect(find.byKey(const ValueKey('edit-course')), findsNothing);
  });
}
