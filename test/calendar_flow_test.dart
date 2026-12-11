import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/models/assessment.dart';
import 'package:campus_life/models/assignment.dart';
import 'package:campus_life/models/event.dart';
import 'package:campus_life/models/project.dart';
import 'package:campus_life/screens/courses/assessment_details.dart';
import 'package:campus_life/screens/courses/assignment_details.dart';
import 'package:campus_life/screens/courses/project_details.dart';
import 'package:campus_life/screens/event_screen.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      140,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  late Directory directory;
  late File file;
  late SemesterStore store;
  final today = DateTime(2026, 12, 12);

  setUpAll(() async {
    for (final (family, path) in [
      ('B Nazanin', 'b_nazanin/BNazanin'),
      ('Inter', 'inter/Inter'),
    ]) {
      await (FontLoader(family)
            ..addFont(rootBundle.load('assets/fonts/$path-Regular.ttf'))
            ..addFont(rootBundle.load('assets/fonts/$path-Bold.ttf')))
          .load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-life-calendar-');
    file = File('${directory.path}/data.json');
    store = await SemesterStore.open(file);
    await store.completeOnboarding();
  });
  tearDown(() => directory.delete(recursive: true));

  Future<void> openCalendar(WidgetTester tester, {GlobalKey? boundary}) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: CampusLifeApp(openStore: () async => store, now: () => today),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const ValueKey('destination-3')));
  }

  Finder day(DateTime date) => find.byKey(
    ValueKey(
      'calendar-day-${DateTime.utc(date.year, date.month, date.day).toIso8601String()}',
    ),
  );

  Future<void> selectFilter(
    WidgetTester tester,
    String label,
    String option,
  ) async {
    final field = find.byWidgetPredicate(
      (widget) =>
          widget is InputDecorator && widget.decoration.labelText == label,
    );
    await tap(tester, field);
    await tap(tester, find.text(option).last);
  }

  testWidgets(
    'Calendar routes to persisted originals and follows an extended deadline across months',
    (tester) async {
      final originalDay = DateTime(today.year, today.month + 1, 0, 9);
      final movedDay = DateTime(today.year, today.month + 1, 1, 23, 59);
      await tester.runAsync(() async {
        await store.updatePreferences(locale: 'en', weekStart: DateTime.monday);
        await store.createSemester(
          title: 'Calendar term',
          startDate: DateTime.utc(today.year, today.month),
          endDate: DateTime.utc(today.year, today.month + 3),
        );
        final course = await store.saveCourse(
          title: 'Computing',
          code: 'CS1',
          instructor: 'Tutor',
          credits: 3,
          colorHex: '#2563EB',
        );
        final other = await store.saveCourse(
          title: 'Mathematics',
          code: 'MA1',
          instructor: 'Tutor',
          credits: 3,
          colorHex: '#2563EB',
        );
        await store.saveAssignment(
          Assignment(
            id: 'assignment',
            courseId: course.id,
            title: 'Write report',
            description: '',
            createdAt: DateTime(today.year, today.month),
            deadline: originalDay,
            questionCount: 0,
            items: [],
          ),
        );
        await store.saveProject(
          Project(
            id: 'project',
            courseId: course.id,
            title: 'Term project',
            createdAt: DateTime(today.year, today.month),
            phases: [
              ProjectPhase(
                id: 'phase',
                title: 'Research sources',
                deadline: DateTime.utc(
                  originalDay.year,
                  originalDay.month,
                  originalDay.day,
                ),
                tasks: [],
              ),
            ],
          ),
        );
        await store.saveAssessment(
          Assessment(
            id: 'exam',
            courseId: course.id,
            title: 'Written exam',
            type: AssessmentType.midterm,
            scheduledAt: originalDay,
            location: 'Lab',
            preparation: 0,
          ),
        );
        await store.saveAssessment(
          Assessment(
            id: 'quiz',
            courseId: other.id,
            title: 'Numbers quiz',
            type: AssessmentType.quiz,
            scheduledAt: originalDay,
            location: 'Lab',
            preparation: 0,
          ),
        );
        await store.saveEvent(
          Event(id: 'event', title: 'Club meeting', dateTime: originalDay),
        );
        store = await SemesterStore.open(file);
      });
      await openCalendar(tester);
      expect(
        tester.getCenter(find.text('Mon')).dx,
        lessThan(tester.getCenter(find.text('Sun')).dx),
      );
      await tap(tester, day(originalDay));
      await tap(tester, find.text('Week'));
      await tap(tester, find.text('Club meeting'));
      expect(
        tester.widget<EventScreen>(find.byType(EventScreen)).eventId,
        'event',
      );
      await tester.pageBack();
      await tester.pumpAndSettle();

      await selectFilter(tester, 'Activity type', 'Quiz');
      await tap(tester, find.text('Numbers quiz'));
      expect(
        tester
            .widget<AssessmentDetails>(find.byType(AssessmentDetails))
            .assessmentId,
        'quiz',
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await selectFilter(tester, 'Course', 'Computing');
      expect(find.text('No activities for this day.'), findsOneWidget);
      await selectFilter(tester, 'Activity type', 'All activities');
      expect(find.text('Numbers quiz'), findsNothing);
      expect(find.text('Club meeting'), findsNothing);

      await tap(tester, find.text('Research sources'));
      final phase = tester.widget<ProjectPhaseDetails>(
        find.byType(ProjectPhaseDetails),
      );
      expect((phase.projectId, phase.phaseId), ('project', 'phase'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Written exam'));
      expect(
        tester
            .widget<AssessmentDetails>(find.byType(AssessmentDetails))
            .assessmentId,
        'exam',
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Write report'));
      expect(
        tester
            .widget<AssignmentDetails>(find.byType(AssignmentDetails))
            .assignmentId,
        'assignment',
      );
      await tap(tester, find.byKey(const ValueKey('extend-deadline')));
      await tester.enterText(
        find.byKey(const ValueKey('extension-date')),
        const SemesterCopy(false).date(movedDay),
      );
      final save = find.byKey(const ValueKey('save-extension'));
      await tester.ensureVisible(save);
      await tester.runAsync(() async {
        await tester.tap(save);
        for (
          var attempt = 0;
          attempt < 100 && store.assignment('assignment').extensions.isEmpty;
          attempt++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();
      expect(save, findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Write report'), findsNothing);

      await tap(tester, find.text('Month'));
      await tap(tester, find.byTooltip('Next period'));
      expect(day(movedDay), findsOneWidget);
      await tap(tester, find.text('Write report'));
      expect(
        tester
            .widget<AssignmentDetails>(find.byType(AssignmentDetails))
            .assignmentId,
        'assignment',
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Week'));
      await tap(tester, find.text('Write report'));
      expect(
        tester
            .widget<AssignmentDetails>(find.byType(AssignmentDetails))
            .assignmentId,
        'assignment',
      );
      final reopened = (await tester.runAsync(() => SemesterStore.open(file)))!;
      expect(reopened.assignments, hasLength(1));
      expect(
        reopened.assignment('assignment').effectiveDeadline.toLocal(),
        movedDay,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, mode) in [
    (320.0, 'light'),
    (360.0, 'dark'),
    (393.0, 'light'),
    (412.0, 'light'),
    (412.0, 'dark'),
  ]) {
    testWidgets(
      'Jalali boundary and RTL Calendar layout at $width dp in $mode',
      (tester) async {
        tester.view.physicalSize = Size(width, 892);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final firstNextMonth = Jalali.fromDateTime(today)
            .withDay(1)
            .addMonths(1);
        final nextDay = firstNextMonth.toDateTime();
        final lastDay = firstNextMonth.addDays(-1).toDateTime();
        await tester.runAsync(() async {
          await store.updatePreferences(
            locale: 'fa',
            theme: mode,
            weekStart: DateTime.friday,
          );
          await store.saveEvent(
            Event(id: 'before', title: 'مطالعه گروهی', dateTime: lastDay),
          );
          await store.saveEvent(
            Event(
              id: 'after',
              title: 'جلسه باشگاه',
              dateTime: DateTime(
                nextDay.year,
                nextDay.month,
                nextDay.day,
                12,
                30,
              ),
            ),
          );
        });
        final boundary = GlobalKey();
        await openCalendar(tester, boundary: boundary);
        expect(
          tester.getCenter(find.text('جمعه')).dx,
          greaterThan(tester.getCenter(find.text('۵شنبه')).dx),
        );
        await tap(tester, day(lastDay));
        expect(
          find.textContaining(const SemesterCopy(true).date(lastDay)),
          findsOneWidget,
        );
        if (width == 412) {
          await tester.runAsync(() => capture(boundary, '$mode-month'));
        }
        await tap(tester, find.byTooltip('بازه بعد'));
        expect(day(nextDay), findsOneWidget);
        await tap(tester, find.text('هفته'));
        expect(
          find.textContaining(const SemesterCopy(true).date(nextDay)),
          findsOneWidget,
        );
        expect(find.text('جلسه باشگاه'), findsOneWidget);
        expect(find.text('مطالعه گروهی'), findsNothing);
        if (width == 412) {
          await tester.runAsync(() => capture(boundary, '$mode-week'));
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> capture(GlobalKey boundary, String name) async {
  final box =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await box.toImage();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File('.scratch/campus-life/13-calendar-$name.png')
      .writeAsBytesSync(bytes!.buffer.asUint8List());
}
