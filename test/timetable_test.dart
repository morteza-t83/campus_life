import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/models/timetable_session.dart';
import 'package:campus_life/screens/timetable_screen.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:campus_life/theme/campus_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    for (final (family, path) in [
      ('B Nazanin', 'b_nazanin/BNazanin'),
      ('Inter', 'inter/Inter'),
    ]) {
      final loader = FontLoader(family);
      for (final weight in ['Regular', 'Bold']) {
        loader.addFont(rootBundle.load('assets/fonts/$path-$weight.ttf'));
      }
      await loader.load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  testWidgets('the weekly view preserves weekdays and permits conflicts', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('campus-timetable-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/data.json');
    final store = await tester.runAsync(() async {
      final store = await SemesterStore.open(file);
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
        colorHex: '#2563EB',
      );
      TimetableSession session(int endMinute) => TimetableSession(
        id: 'physics-session',
        courseId: course.id,
        weekday: DateTime.saturday,
        startMinute: 480,
        endMinute: endMinute,
        room: 'Hall A',
        weekly: false,
      );
      expect(() => session(480), throwsArgumentError);
      await store.saveTimetableSession(session(540));
      await store.saveTimetableSession(session(570));
      return SemesterStore.open(file);
    });
    final session = store!.timetableSessions.single;
    expect(session.endMinute, 570);
    expect(session.weekly, isFalse);

    final preview = GlobalKey();
    Future<void> show(bool persian, {bool dark = false}) => tester.pumpWidget(
      MaterialApp(
        locale: Locale(persian ? 'fa' : 'en'),
        supportedLocales: const [Locale('fa'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: campusTheme(
          Locale(persian ? 'fa' : 'en'),
          dark ? Brightness.dark : Brightness.light,
        ),
        home: RepaintBoundary(
          key: preview,
          child: Scaffold(
            body: Directionality(
              textDirection: persian ? TextDirection.rtl : TextDirection.ltr,
              child: TimetableScreen(
                store: store,
                copy: SemesterCopy(persian),
                onOpenCourses: () {},
              ),
            ),
          ),
        ),
      ),
    );
    final saturday = find.byKey(const ValueKey('timetable-day-6'));
    final monday = find.byKey(const ValueKey('timetable-day-1'));
    await show(false);
    expect(
      tester.getCenter(saturday).dx,
      lessThan(tester.getCenter(monday).dx),
    );
    await tester.tap(saturday);
    await tester.pump();
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Dr Ada • Hall A'), findsOneWidget);
    expect(find.text('Does not repeat'), findsOneWidget);
    await tester.tap(find.text('Physics'));
    await tester.pumpAndSettle();
    expect(find.text('Edit session'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Hall A'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => store.updatePreferences(locale: 'fa', weekStart: DateTime.monday),
    );
    await show(true);
    expect(
      tester.getCenter(monday).dx,
      greaterThan(tester.getCenter(saturday).dx),
    );
    expect(find.text('Physics'), findsOneWidget);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [320.0, 360.0, 393.0, 412.0]) {
      await tester.binding.setSurfaceSize(Size(width, 892));
      for (final dark in [false, true]) {
        await show(true, dark: dark);
        await tester.pumpAndSettle();
        expect(find.text('Physics'), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (width == 412 && Platform.environment['CAPTURE_TIMETABLE'] == '1') {
          await tester.runAsync(() async {
            final boundary =
                preview.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final theme = dark ? 'dark' : 'light';
            await File('.scratch/campus-life/12-timetable-$theme.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      }
    }
    await tester.tap(monday);
    await tester.pump();
    expect(find.text('Physics'), findsNothing);

    await tester.runAsync(
      () => store.saveTimetableSession(
        TimetableSession(
          id: 'monday-session',
          courseId: session.courseId,
          weekday: DateTime.monday,
          startMinute: 420,
          endMinute: 480,
          room: 'Hall B',
          weekly: true,
        ),
      ),
    );
    await show(false);
    final warning = find.text(
      'This session overlaps another session. You can still save it.',
    );
    Future<void> openAdd() async {
      await tester.ensureVisible(find.text('Add session'));
      await tester.tap(find.text('Add session'));
      await tester.pumpAndSettle();
    }

    await openAdd();
    expect(warning, findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(saturday);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Physics'));
    await tester.pumpAndSettle();
    expect(warning, findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    for (final (width, persian, dark) in [
      (320.0, true, true),
      (360.0, false, true),
      (393.0, true, false),
    ]) {
      await tester.binding.setSurfaceSize(Size(width, 892));
      await show(persian, dark: dark);
      await tester.pumpAndSettle();
      final add = find.text(persian ? 'افزودن جلسه' : 'Add session');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      final localizedWarning = persian
          ? find.text(
              'این جلسه با جلسه‌ای دیگر هم‌پوشانی دارد. همچنان می‌توانید آن را ذخیره کنید.',
            )
          : warning;
      expect(localizedWarning, findsOneWidget);
      expect(
        Directionality.of(tester.element(localizedWarning)),
        persian ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
    await tester.binding.setSurfaceSize(const Size(412, 892));
    await show(false);
    await tester.pumpAndSettle();
    await openAdd();
    expect(warning, findsOneWidget);
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(save);
    await tester.runAsync(() => tester.tap(save));
    for (
      var attempt = 0;
      attempt < 50 && store.timetableSessions.length < 3;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pumpAndSettle();
    expect(find.text('Physics'), findsNWidgets(2));
    final reopened = await tester.runAsync(() => SemesterStore.open(file));
    expect(
      reopened!.timetableSessions.where(
        (item) => item.weekday == DateTime.saturday,
      ),
      hasLength(2),
    );
  });
}
