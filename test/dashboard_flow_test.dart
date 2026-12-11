import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/forms/assignment_form.dart';
import 'package:campus_life/screens/courses/project_details.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/dashboard_demo.dart';

void main() {
  late Directory directory;
  late File file;
  late SemesterStore store;

  setUpAll(() async {
    for (final (family, path) in [
      ('Inter', 'inter/Inter'),
      ('B Nazanin', 'b_nazanin/BNazanin'),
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
    directory = await Directory.systemTemp.createTemp('campus-dashboard-');
    file = File('${directory.path}/data.json');
    store = await SemesterStore.open(file);
    await store.completeOnboarding();
  });

  tearDown(() => directory.delete(recursive: true));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> settleAssignmentSave(WidgetTester tester) async {
    final form = find.byType(AssignmentForm);
    for (
      var attempt = 0;
      attempt < 50 && form.evaluate().isNotEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
    expect(form, findsNothing);
  }

  Future<void> pumpApp(WidgetTester tester, {GlobalKey? boundary}) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: CampusLifeApp(
          openStore: () async => store,
          now: () => sampleDay,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> capture(
    WidgetTester tester,
    GlobalKey boundary,
    String name,
  ) async {
    await tester.runAsync(() async {
      final image =
          await (boundary.currentContext!.findRenderObject()
                  as RenderRepaintBoundary)
              .toImage();
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final output = Directory('.scratch/campus-life');
      await output.create(recursive: true);
      await File('${output.path}/14-$name.png')
          .writeAsBytes(png.buffer.asUint8List());
      image.dispose();
    });
  }

  testWidgets('empty Semester has no sample records after reload', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await store.updatePreferences(locale: 'en');
      await store.createSemester(
        title: 'Empty term',
        startDate: sampleDay,
        endDate: sampleDay.add(const Duration(days: 60)),
      );
      store = await SemesterStore.open(file);
    });
    await pumpApp(tester);
    expect(find.text('No upcoming deadlines'), findsOneWidget);
    expect(find.text('No classes today'), findsOneWidget);
    expect(find.text('No upcoming Assessments or Events'), findsOneWidget);
    expect(store.activeCourses, isEmpty);
  });

  testWidgets(
    'dashboard creation appears on Course and Calendar after reload',
    (tester) async {
      await tester.runAsync(() async {
        await populateDemoSemester(store);
        await store.updatePreferences(locale: 'en');
      });
      await pumpApp(tester);
      await tap(tester, find.text('Add Assignment'));
      final title = find.byKey(const ValueKey('assignment-title'));
      final date = find.byKey(const ValueKey('assignment-deadline'));
      await tester.enterText(title, 'Dashboard-created assignment');
      await tester.ensureVisible(date);
      await tester.enterText(date, '2026/12/12');
      await tap(tester, find.byKey(const ValueKey('save-assignment')));
      await settleAssignmentSave(tester);
      await tap(tester, find.text('Dashboard-created assignment'));
      await tap(tester, find.byKey(const ValueKey('edit-assignment')));
      await tester.enterText(title, 'Revised dashboard assignment');
      await tap(tester, find.byKey(const ValueKey('save-assignment')));
      await settleAssignmentSave(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      store = (await tester.runAsync(() => SemesterStore.open(file)))!;
      await pumpApp(tester);
      expect(find.text('Revised dashboard assignment'), findsOneWidget);
      await tap(tester, find.byKey(const ValueKey('destination-2')));
      await tap(tester, find.text(store.activeCourses.single.title));
      await tap(tester, find.text('Assignments'));
      expect(find.text('Revised dashboard assignment'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('destination-3')));
      await tap(tester, find.text('Revised dashboard assignment'));
      expect(find.byKey(const ValueKey('edit-assignment')), findsOneWidget);
    },
  );

  for (final width in [320.0, 360.0, 393.0, 412.0]) {
    for (final locale in ['fa', 'en']) {
      for (final theme in ['light', 'dark']) {
        testWidgets('populated dashboard $width $locale $theme', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 892);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.runAsync(() async {
            await populateDemoSemester(store);
            await store.updatePreferences(locale: locale, theme: theme);
            store = await SemesterStore.open(file);
          });
          final boundary = GlobalKey();
          await pumpApp(tester, boundary: boundary);
          if (width == 412) {
            await capture(tester, boundary, 'dashboard-$locale-$theme');
          }
          expect(find.textContaining('Engineering Lab 12'), findsOneWidget);
          expect(find.text('Analyze search trees'), findsNothing);
          await tap(tester, find.text('Build the prototype'));
          expect(find.byType(ProjectPhaseDetails), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tap(
            tester,
            find.text(locale == 'en' ? 'Add Assignment' : 'افزودن تمرین'),
          );
          expect(find.byType(AssignmentForm), findsOneWidget);
          tester.view.viewInsets = const FakeViewPadding(bottom: 280);
          await tester.ensureVisible(
            find.byKey(const ValueKey('assignment-title')),
          );
          await tester.pumpAndSettle();
          tester.view.resetViewInsets();
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tap(tester, find.byKey(const ValueKey('destination-2')));
          if (width == 412) {
            await capture(tester, boundary, 'courses-$locale-$theme');
          }
          await tap(tester, find.text(store.activeCourses.single.title));
          await tap(
            tester,
            find.text(locale == 'en' ? 'Assignments' : 'تمرین‌ها'),
          );
          if (width == 412) {
            await capture(tester, boundary, 'assignments-$locale-$theme');
          }
          await tap(tester, find.text('Analyze search trees'));
          await tap(tester, find.byKey(const ValueKey('extend-deadline')));
          expect(find.byKey(const ValueKey('save-extension')), findsOneWidget);
          if (width == 412) {
            await capture(tester, boundary, 'extension-$locale-$theme');
          }
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tap(tester, find.byKey(const ValueKey('destination-1')));
          if (width == 412) {
            await capture(tester, boundary, 'timetable-$locale-$theme');
          }
          await tap(tester, find.byKey(const ValueKey('destination-3')));
          if (width == 412) {
            await capture(tester, boundary, 'calendar-$locale-$theme');
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
