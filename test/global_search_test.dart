import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/forms/timetable_session_form.dart';
import 'package:campus_life/screens/courses/assessment_details.dart';
import 'package:campus_life/screens/courses/assignment_details.dart';
import 'package:campus_life/screens/courses/course_details.dart';
import 'package:campus_life/screens/courses/project_details.dart';
import 'package:campus_life/screens/event_screen.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/dashboard_demo.dart';

void main() {
  late Directory directory;
  late SemesterStore reopened;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-search-');
    final file = File('${directory.path}/data.json');
    final store = await SemesterStore.open(file);
    await store.completeOnboarding(locale: 'en');
    await populateDemoSemester(store);
    reopened = await SemesterStore.open(file);
  });

  tearDown(() => directory.delete(recursive: true));

  testWidgets('Global Search filters and opens original persisted records', (
    tester,
  ) async {
    await tester.pumpWidget(CampusLifeApp(openStore: () async => reopened));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('destination-2')));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('open-global-search'));
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(find.text('Enter a term to start searching.'), findsOneWidget);

    Future<void> query(String text) async {
      await tester.enterText(
        find.byKey(const ValueKey('global-search-query')),
        text,
      );
      await tester.pumpAndSettle();
    }

    Future<void> open(String title, Type destination) async {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.byType(destination), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }

    await query('search TREES');
    expect(find.text('Analyze search trees'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Projects'));
    await tester.pumpAndSettle();
    expect(find.text('No results found.'), findsOneWidget);
    await query('build prototype');
    await open('Build the prototype', ProjectPhaseDetails);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await query('unbalanced');
    await open('Analyze search trees', AssignmentDetails);
    await query('hall traversal');
    await open('Graph traversal quiz', AssessmentDetails);
    await query('دانشجویی');
    await open(
      'نشست دانشجویی درباره طراحی و ساخت برنامه‌های دانشگاهی',
      EventScreen,
    );

    const course =
        'Data Structures and Algorithm Design · ساختمان داده و طراحی الگوریتم';
    await query('Engineering Lab ۱۲');
    await open(course, TimetableSessionForm);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Courses'));
    await tester.pumpAndSettle();
    await query('cs204');
    await open(course, CourseDetails);
    await tester.tap(find.text(course));
    await tester.pumpAndSettle();
    final original = reopened.activeCourses.single;
    await tester.runAsync(
      () => reopened.saveCourse(
        id: original.id,
        title: 'Updated course',
        code: original.code,
        instructor: original.instructor,
        credits: original.credits,
        colorHex: original.colorHex,
      ),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Updated course'), findsOneWidget);
    expect(find.text(course), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a term to start searching.'), findsOneWidget);
  });

  testWidgets('Search fits the target widths in both languages and themes', (
    tester,
  ) async {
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

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    for (final locale in ['fa', 'en']) {
      for (final theme in ['light', 'dark']) {
        await tester.runAsync(
          () => reopened.updatePreferences(locale: locale, theme: theme),
        );
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: CampusLifeApp(openStore: () async => reopened),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('destination-2')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('open-global-search')));
        await tester.pumpAndSettle();
        final field = find.byKey(const ValueKey('global-search-query'));
        await tester.enterText(field, 'CS204 structures');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        for (final width in [320.0, 360.0, 393.0, 412.0]) {
          tester.view.physicalSize = Size(width, 892);
          await tester.pumpAndSettle();
          expect(find.byType(ChoiceChip), findsNWidgets(4));
          expect(tester.takeException(), isNull);
        }
        if (locale == 'fa') {
          await tester.runAsync(() async {
            final render =
                boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary;
            final image = await render.toImage();
            final png = (await image.toByteData(
              format: ui.ImageByteFormat.png,
            ))!;
            await File('.scratch/campus-life/17-search-$theme.png')
                .writeAsBytes(png.buffer.asUint8List());
            image.dispose();
          });
        }
      }
    }
  });
}
