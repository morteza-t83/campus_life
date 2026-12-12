import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/models/assessment.dart';
import 'package:campus_life/models/assignment.dart';
import 'package:campus_life/models/event.dart';
import 'package:campus_life/models/project.dart';
import 'package:campus_life/reminders/reminder_scheduler.dart';
import 'package:campus_life/screens/event_screen.dart';
import 'package:campus_life/screens/notifications_screen.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/dashboard_demo.dart';

import 'support/fake_reminder_scheduler.dart';

void main() {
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

  test(
    'legacy Events set to No reminder stay off when a default is saved',
    () async {
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/data.json');
      final original = await SemesterStore.open(file);
      final event = Event(
        id: 'legacy',
        title: 'Seminar',
        dateTime: DateTime(2027, 1, 2, 14),
      );
      await original.saveEvent(event);
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      (data['events'] as List).single.remove('useDefaultReminder');
      await file.writeAsString(jsonEncode(data));

      final store = await SemesterStore.open(file);
      final scheduler = FakeScheduler();
      await store.updateReminderTiming(30);
      await reconcileReminders(store, scheduler);
      expect(scheduler.alerts, isEmpty);
      await store.updateReminderTiming(null, sourceKey: 'event:legacy');
      await reconcileReminders(store, scheduler);
      expect(scheduler.alerts.single.at, DateTime(2027, 1, 2, 13, 30));
    },
  );

  test(
    'saved Event timing reconciles across reload and permission denial',
    () async {
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/data.json');
      var store = await SemesterStore.open(file);
      final event = Event(
        id: store.newEventId(),
        title: 'Seminar',
        dateTime: DateTime(2027, 1, 2, 14),
        reminderMinutes: 30,
      );
      await store.saveEvent(event);
      store = await SemesterStore.open(file);
      final scheduler = FakeScheduler();
      expect(
        await reconcileReminders(store, scheduler),
        ReminderStatus.scheduled,
      );
      expect(scheduler.alerts.single.key, 'event:${event.id}');
      expect(scheduler.alerts.single.at, DateTime(2027, 1, 2, 13, 30));
      expect(scheduler.alerts.single.title, 'رویداد: Seminar');
      expect(scheduler.alerts.single.body, '۳۰ دقیقه تا شروع');
      await store.updateReminderTiming(0, sourceKey: 'event:${event.id}');
      await store.updatePreferences(theme: 'light', locale: 'en');
      await reconcileReminders(store, scheduler);
      expect(scheduler.alerts.single.at, event.dateTime);
      expect(scheduler.alerts.single.title, 'Event: Seminar');
      expect(scheduler.alerts.single.body, 'Starts now');
      scheduler.status = ReminderStatus.denied;
      expect(await reconcileReminders(store, scheduler), ReminderStatus.denied);
      expect(store.events.single.title, 'Seminar');
    },
  );
  test(
    'an extended deadline replaces the alert and completion cancels it',
    () async {
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      final store = await SemesterStore.open(
        File('${directory.path}/data.json'),
      );
      final now = DateTime(2027, 1, 1);
      await store.createSemester(
        title: 'Winter',
        startDate: now,
        endDate: DateTime(2027, 4, 1),
      );
      final course = await store.saveCourse(
        title: 'Algorithms',
        code: 'CS1',
        instructor: 'Instructor',
        credits: 3,
        colorHex: '#2563EB',
      );
      final assignment = Assignment(
        id: store.newAssignmentId(),
        courseId: course.id,
        title: 'Trees',
        description: '',
        createdAt: now,
        deadline: DateTime(2027, 1, 3, 10),
        questionCount: 0,
        items: [],
      );
      await store.updatePreferences(theme: 'light', locale: 'en');
      await store.updateReminderTiming(60);
      await store.saveAssignment(assignment);
      final scheduler = FakeScheduler();
      await reconcileReminders(store, scheduler);
      final key = scheduler.alerts.single.key;
      expect(scheduler.alerts.single.at, DateTime(2027, 1, 3, 9));
      expect(scheduler.alerts.single.title, 'Assignment: Trees');
      expect(scheduler.alerts.single.body, 'Algorithms · Due in 1 hour');
      await store.updateReminderTiming(15, sourceKey: key);
      final extended = assignment.extendDeadline(DateTime(2027, 1, 5, 15));
      await store.saveAssignment(extended);
      await reconcileReminders(store, scheduler);
      expect(scheduler.alerts.single.key, key);
      expect(scheduler.alerts.single.at, DateTime(2027, 1, 5, 14, 45));
      expect(scheduler.alerts.single.body, 'Algorithms · Due in 15 minutes');
      await store.saveAssignment(extended.copyWith(isCompleted: true));
      await reconcileReminders(store, scheduler);
      expect(scheduler.alerts, isEmpty);
    },
  );

  test(
    'phase and assessment alerts follow default timing and phase completion',
    () async {
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      final store = await SemesterStore.open(
        File('${directory.path}/data.json'),
      );
      final now = DateTime(2027, 1, 1);
      final due = DateTime(2027, 1, 5, 12);
      await store.createSemester(title: 'Winter', startDate: now, endDate: due);
      final course = await store.saveCourse(
        title: 'Algorithms',
        code: 'CS1',
        instructor: 'Instructor',
        credits: 3,
        colorHex: '#2563EB',
      );
      final phase = ProjectPhase(
        id: 'prototype',
        title: 'Prototype',
        deadline: due,
        tasks: [],
      );
      final project = Project(
        id: store.newProjectId(),
        courseId: course.id,
        title: 'Capstone',
        phases: [phase],
        createdAt: now,
      );
      await store.saveProject(project);
      for (final type in [AssessmentType.midterm, AssessmentType.quiz]) {
        await store.saveAssessment(
          Assessment(
            id: store.newAssessmentId(),
            courseId: course.id,
            title: type.name,
            type: type,
            scheduledAt: due,
            location: 'Room 4',
            preparation: 100,
          ),
        );
      }
      final scheduler = FakeScheduler();
      await store.updateReminderTiming(30);
      await reconcileReminders(store, scheduler);
      expect(scheduler.alerts, hasLength(3));
      expect(
        {for (final alert in scheduler.alerts) alert.title: alert.body},
        {
          'مرحله پروژه: Prototype': 'Algorithms · ۳۰ دقیقه تا مهلت تحویل',
          'آزمون: midterm': 'Algorithms · ۳۰ دقیقه تا شروع',
          'آزمونک: quiz': 'Algorithms · ۳۰ دقیقه تا شروع',
        },
      );
      expect(scheduler.alerts.map((alert) => alert.at).toSet(), {
        DateTime(2027, 1, 5, 11, 30),
      });
      await store.saveProject(
        project.copyWith(phases: [phase.copyWith(isCompleted: true)]),
      );
      await reconcileReminders(store, scheduler);
      expect(scheduler.alerts, hasLength(2));
      expect(
        scheduler.alerts.every((alert) => alert.key.startsWith('assessment:')),
        isTrue,
      );
    },
  );

  testWidgets('notification selection opens the original Event', (
    tester,
  ) async {
    final scheduler = FakeScheduler()..status = ReminderStatus.denied;
    addTearDown(scheduler.taps.close);
    late SemesterStore store;
    late Event event;
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      store = await SemesterStore.open(File('${directory.path}/data.json'));
      await store.completeOnboarding(locale: 'en');
      event = Event(
        id: store.newEventId(),
        title: 'Seminar',
        dateTime: DateTime(2027, 1, 2, 14),
        reminderMinutes: 30,
      );
      await store.saveEvent(event);
    });
    tester.view.physicalSize = const Size(320, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      CampusLifeApp(
        openStore: () async => store,
        reminderScheduler: scheduler,
        now: () => DateTime(2027, 1, 1),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('30 minutes before'), findsOneWidget);
    final permission = find.text('Device settings');
    expect(permission, findsOneWidget);
    await tester.tap(permission);
    await tester.pumpAndSettle();
    expect(scheduler.permissionRequests, 1);
    expect(permission, findsNothing);
    await tester.runAsync(() async {
      await store.updateReminderTiming(15, sourceKey: 'event:${event.id}');
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pumpAndSettle();
    expect(scheduler.alerts.single.at, DateTime(2027, 1, 2, 13, 45));
    expect(tester.takeException(), isNull);
    scheduler.taps.add('event:${event.id}');
    await tester.pumpAndSettle();
    expect(find.byType(EventScreen), findsOneWidget);
    expect(find.text('Seminar'), findsOneWidget);
  });

  testWidgets('Notifications fit phone widths in both themes and directions', (
    tester,
  ) async {
    late SemesterStore store;
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      store = await SemesterStore.open(File('${directory.path}/data.json'));
      await store.completeOnboarding();
      await populateDemoSemester(store);
      await store.updateReminderTiming(60);
    });
    final scheduler = FakeScheduler();
    addTearDown(scheduler.taps.close);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final (theme, locale) in [
      ('light', 'fa'),
      ('dark', 'fa'),
      ('light', 'en'),
      ('dark', 'en'),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(
        () => store.updatePreferences(theme: theme, locale: locale),
      );
      tester.view.physicalSize = const Size(412, 892);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: CampusLifeApp(
            openStore: () async => store,
            reminderScheduler: scheduler,
            now: () => sampleDay,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byTooltip(locale == 'fa' ? 'اعلان‌ها' : 'Notifications'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
      for (final width in [412.0, 393.0, 360.0, 320.0]) {
        tester.view.physicalSize = Size(width, 892);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (width == 412 &&
            locale == 'fa' &&
            Platform.environment['CAMPUS_CAPTURE_REMINDERS'] == '1') {
          await tester.runAsync(() async {
            final box =
                boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await box.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            image.dispose();
            await File('build/notifications-$theme.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
          });
        }
      }
    }
  });
}
