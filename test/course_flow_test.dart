import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/models/project.dart';
import 'package:campus_life/models/timetable_session.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump_until.dart';

void main() {
  late Directory directory;
  late File file;
  setUpAll(() async {
    for (final entry in {
      'B Nazanin': 'b_nazanin/BNazanin',
      'Inter': 'inter/Inter',
    }.entries) {
      final loader = FontLoader(entry.key);
      for (final weight in ['Regular', 'Bold']) {
        loader.addFont(
          rootBundle.load('assets/fonts/${entry.value}-$weight.ttf'),
        );
      }
      await loader.load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-life-06-');
    file = File('${directory.path}/data.json');
    final store = await SemesterStore.open(file);
    await store.createSemester(
      title: 'Autumn',
      startDate: DateTime.utc(2026, 9),
      endDate: DateTime.utc(2027, 1),
    );
    await store.completeOnboarding(locale: 'en', theme: 'light');
  });
  tearDown(() => directory.delete(recursive: true));

  Future<void> openApp(WidgetTester tester) async {
    final store = (await tester.runAsync(() => SemesterStore.open(file)))!;
    await tester.pumpWidget(CampusLifeApp(openStore: () async => store));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('destination-2')));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    final button = find.byKey(const ValueKey('save-course'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(button);
    });
    await tester.pump();
    await pumpUntil(
      tester,
      () =>
          button.evaluate().isEmpty ||
          tester.widget<FilledButton>(button).onPressed != null,
      reason: 'Save did not finish for $button',
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillCourse(
    WidgetTester tester, {
    String title = 'Data Structures',
  }) async {
    await tester.enterText(find.byKey(const ValueKey('course-title')), title);
    await tester.enterText(find.byKey(const ValueKey('course-code')), 'CE204');
    await tester.enterText(
      find.byKey(const ValueKey('course-instructor')),
      'Dr Smith',
    );
    await tester.enterText(
      find.byKey(const ValueKey('course-room')),
      'Room 21',
    );
  }

  Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final picture = await boundary.toImage();
      final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
      final output = File('.scratch/campus-life/course-$name.png');
      await output.parent.create(recursive: true);
      await output.writeAsBytes(bytes!.buffer.asUint8List());
      picture.dispose();
    });
  }

  testWidgets('Course filters combine with search and show scheduled days', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final store = await SemesterStore.open(file);
      final first = await store.saveCourse(
        title: 'Algorithms',
        code: 'A',
        instructor: 'Ada',
        credits: 3,
        colorHex: '#2563EB',
      );
      final second = await store.saveCourse(
        title: 'Networks',
        code: 'N',
        instructor: 'Grace',
        credits: 3,
        colorHex: '#0D9488',
      );
      await store.saveTimetableSession(
        TimetableSession(
          id: 'monday-class',
          courseId: first.id,
          weekday: DateTime.monday,
          startMinute: 600,
          endMinute: 660,
          room: 'Lab',
          weekly: true,
        ),
      );
      await store.saveProject(
        Project(
          id: 'network-project',
          courseId: second.id,
          title: 'Routing',
          phases: [],
          createdAt: DateTime(2026, 12, 12),
        ),
      );
    });
    await openApp(tester);
    final day = find.byKey(const ValueKey('course-weekday-filter'));
    final projects = find.byKey(const ValueKey('course-project-filter'));
    expect(find.textContaining('Mon 10:00'), findsOneWidget);
    await tester.tap(day);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monday'));
    await tester.pumpAndSettle();
    expect(find.text('Algorithms'), findsOneWidget);
    expect(find.text('Networks'), findsNothing);
    await tester.tap(projects);
    await tester.pumpAndSettle();
    expect(find.text('No matching Courses'), findsOneWidget);
    await tester.tap(day);
    await tester.pumpAndSettle();
    expect(find.text('Networks'), findsOneWidget);
    expect(find.text('Algorithms'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('course-search')), 'alg');
    await tester.pumpAndSettle();
    expect(find.text('No matching Courses'), findsOneWidget);
  });

  testWidgets('create Course, inspect original details, and reload', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.byKey(const ValueKey('add-course')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('course-title')),
      'Data Structures',
    );
    await tester.enterText(find.byKey(const ValueKey('course-code')), 'CE204');
    await tester.enterText(
      find.byKey(const ValueKey('course-instructor')),
      'Dr Smith',
    );
    await tester.enterText(
      find.byKey(const ValueKey('course-room')),
      'Room 21',
    );
    await save(tester);
    expect(find.text('Data Structures'), findsOneWidget);
    expect(find.text('1 Courses · 3 credits'), findsOneWidget);
    await tester.tap(find.text('Data Structures'));
    await tester.pumpAndSettle();
    expect(find.text('Room 21'), findsOneWidget);
    expect(find.text('CE204'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await openApp(tester);
    expect(find.text('Data Structures'), findsOneWidget);
    expect(find.text('1 Courses · 3 credits'), findsOneWidget);
  });

  testWidgets('required fields and invalid credit bounds keep the form open', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.byKey(const ValueKey('add-course')));
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.text('Enter this field.'), findsNWidgets(3));
    await fillCourse(tester);
    for (final invalid in ['0', '7', '-1', '3.5', 'text', '']) {
      await tester.enterText(
        find.byKey(const ValueKey('course-credits')),
        invalid,
      );
      await save(tester);
      expect(find.text('Credits must be between 1 and 6.'), findsOneWidget);
      expect(find.byKey(const ValueKey('save-course')), findsOneWidget);
    }
    await tester.enterText(find.byKey(const ValueKey('course-credits')), '1');
    await save(tester);
    expect(find.text('1 Courses · 1 credits'), findsOneWidget);
  });

  testWidgets(
    'editing preserves original identity and updates Course and Semester summaries',
    (tester) async {
      await openApp(tester);
      await tester.tap(find.byKey(const ValueKey('add-course')));
      await tester.pumpAndSettle();
      await fillCourse(tester);
      await save(tester);
      final card = find
          .ancestor(
            of: find.text('Data Structures'),
            matching: find.byType(InkWell),
          )
          .first;
      final originalKey = tester.widget(card).key!;
      await tester.tap(find.text('Data Structures'));
      await tester.pumpAndSettle();
      final created = tester
          .widgetList<Text>(find.byType(Text))
          .firstWhere((text) => text.data?.startsWith('Created:') ?? false)
          .data;
      await tester.tap(find.byKey(const ValueKey('edit-course')));
      await tester.pumpAndSettle();
      await fillCourse(tester, title: 'Advanced Algorithms');
      await tester.enterText(find.byKey(const ValueKey('course-credits')), '٦');
      await tester.ensureVisible(find.byKey(const ValueKey('color-#0D9488')));
      await tester.tap(find.byKey(const ValueKey('color-#0D9488')));
      await save(tester);
      expect(find.text('Advanced Algorithms'), findsOneWidget);
      expect(find.text('6 credits'), findsOneWidget);
      expect(find.text(created!), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(originalKey), findsOneWidget);
      expect(find.text('1 Courses · 6 credits'), findsOneWidget);
      final pill = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('6 credits'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (pill.decoration! as BoxDecoration).color,
        const Color(0xfff0fdfa),
      );
      await tester.tap(find.byKey(const ValueKey('add-course')));
      await tester.pumpAndSettle();
      await fillCourse(tester, title: 'Operating Systems');
      await save(tester);
      expect(find.text('2 Courses · 9 credits'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('destination-4')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Semester'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Semester'));
      await tester.pumpAndSettle();
      expect(find.text('9 credits'), findsOneWidget);
      expect(find.text('2 Courses'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await openApp(tester);
      expect(find.byKey(originalKey), findsOneWidget);
      expect(find.text('2 Courses · 9 credits'), findsOneWidget);
      await tester.tap(find.text('Advanced Algorithms'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('edit-course')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Semantics>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey('color-#0D9488')),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .selected,
        isTrue,
      );
    },
  );

  testWidgets(
    'Course search filters existing records and opens original details',
    (tester) async {
      await openApp(tester);
      await tester.tap(find.byKey(const ValueKey('add-course')));
      await tester.pumpAndSettle();
      await fillCourse(tester);
      await save(tester);
      await tester.enterText(
        find.byKey(const ValueKey('course-search')),
        'missing',
      );
      await tester.pumpAndSettle();
      expect(find.text('Data Structures'), findsNothing);
      expect(find.text('No matching Courses'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('course-search')),
        'ce204',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Data Structures'));
      await tester.pumpAndSettle();
      expect(find.text('Room 21'), findsOneWidget);
    },
  );

  testWidgets('Latin Course codes explicitly use Inter in Persian forms', (
    tester,
  ) async {
    final store = (await tester.runAsync(() async {
      final store = await SemesterStore.open(file);
      await store.completeOnboarding(locale: 'fa');
      return store;
    }))!;
    await tester.pumpWidget(CampusLifeApp(openStore: () async => store));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('destination-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-course')));
    await tester.pumpAndSettle();
    final code = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const ValueKey('course-code')),
        matching: find.byType(TextField),
      ),
    );
    expect(code.style?.fontFamily, 'Inter');
  });

  testWidgets(
    'Persian Course inputs render Latin runs in Inter while composing',
    (tester) async {
      final store = (await tester.runAsync(() async {
        final store = await SemesterStore.open(file);
        await store.completeOnboarding(locale: 'fa');
        return store;
      }))!;
      await tester.pumpWidget(CampusLifeApp(openStore: () async => store));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('destination-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-course')));
      await tester.pumpAndSettle();
      for (final field in [
        'course-title',
        'course-instructor',
        'course-room',
      ]) {
        final finder = find.byKey(ValueKey(field));
        await tester.enterText(finder, 'دکتر Smith');
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(
            text: 'دکتر Smith',
            selection: TextSelection.collapsed(offset: 10),
            composing: TextRange(start: 5, end: 10),
          ),
        );
        await tester.pump();
        final editable = tester.state<EditableTextState>(
          find.descendant(of: finder, matching: find.byType(EditableText)),
        );
        final span = editable.renderEditable.text!;
        final latin = <TextSpan>[];
        span.visitChildren((current) {
          if (current is TextSpan && current.text == 'Smith') {
            latin.add(current);
          }
          return true;
        });
        expect(latin.any((part) => part.style?.fontFamily == 'Inter'), isTrue);
        expect(span.toPlainText(), 'دکتر Smith');
      }
    },
  );

  testWidgets(
    'failed save preserves committed Course and supports retry or cancel',
    (tester) async {
      await openApp(tester);
      await tester.tap(find.byKey(const ValueKey('add-course')));
      await tester.pumpAndSettle();
      await fillCourse(tester);
      await save(tester);
      await tester.tap(find.text('Data Structures'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('edit-course')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('course-title')),
        'Unsaved name',
      );
      await tester.runAsync(() => Directory('${file.path}.pending').create());
      await save(tester);
      expect(find.text('Could not save. Please try again.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await openApp(tester);
      expect(find.text('Data Structures'), findsOneWidget);
      expect(find.text('Unsaved name'), findsNothing);
      await tester.runAsync(() => Directory('${file.path}.pending').delete());
      await tester.tap(find.text('Data Structures'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('edit-course')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('course-title')),
        'Retry name',
      );
      await tester.runAsync(() => Directory('${file.path}.pending').create());
      await save(tester);
      await tester.runAsync(() => Directory('${file.path}.pending').delete());
      await save(tester);
      expect(find.text('Retry name'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('edit-course')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('course-title')),
        'Cancelled name',
      );
      await tester.ensureVisible(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Retry name'), findsOneWidget);
      expect(find.text('Cancelled name'), findsNothing);
    },
  );

  for (final width in [320.0, 360.0, 393.0, 412.0]) {
    for (final locale in ['fa', 'en']) {
      for (final theme in ['light', 'dark']) {
        testWidgets('Course form, cards and four tabs at $width $locale $theme', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 892);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetViewInsets);
          final store = (await tester.runAsync(() async {
            final store = await SemesterStore.open(file);
            await store.completeOnboarding(locale: locale, theme: theme);
            return store;
          }))!;
          final boundary = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: CampusLifeApp(openStore: () async => store),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('destination-2')));
          await tester.pumpAndSettle();
          final persian = locale == 'fa';
          final title = persian
              ? 'ساختمان داده‌ها و الگوریتم‌های پیشرفته برای دانشجویان مهندسی کامپیوتر'
              : 'Advanced Data Structures and Algorithms for Computer Engineering';
          await tester.tap(find.byKey(const ValueKey('add-course')));
          await tester.pumpAndSettle();
          tester.view.viewInsets = const FakeViewPadding(bottom: 300);
          await fillCourse(tester, title: title);
          await tester.enterText(
            find.byKey(const ValueKey('course-credits')),
            persian ? '۳' : '3',
          );
          final accent = find.byKey(
            ValueKey('color-${persian ? '#0D9488' : '#7C3AED'}'),
          );
          await tester.ensureVisible(accent);
          await tester.pumpAndSettle();
          await tester.tap(accent);
          await tester.ensureVisible(find.byKey(const ValueKey('save-course')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (width == 412) {
            await capture(tester, boundary, 'form-$locale-$theme');
          }
          await save(tester);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          expect(find.text(title), findsOneWidget);
          final creditLabel = persian ? '۳ واحد' : '3 credits';
          final creditPill = tester.widget<Container>(
            find
                .ancestor(
                  of: find.text(creditLabel),
                  matching: find.byType(Container),
                )
                .first,
          );
          final expectedFill = persian
              ? (theme == 'dark' ? 0xff134e4a : 0xfff0fdfa)
              : (theme == 'dark' ? 0xff4c1d95 : 0xfff5f3ff);
          expect(
            (creditPill.decoration! as BoxDecoration).color,
            Color(expectedFill),
          );
          expect(
            Directionality.of(tester.element(find.text(title))),
            persian ? TextDirection.rtl : TextDirection.ltr,
          );
          if (width == 412) {
            await capture(tester, boundary, 'list-$locale-$theme');
          }
          await tester.tap(find.text(title));
          await tester.pumpAndSettle();
          expect(find.text('Room 21'), findsOneWidget);
          expect(
            find.byKey(const ValueKey('course-tab-3')).hitTestable(),
            findsOneWidget,
          );
          for (var tab = 1; tab < 3; tab++) {
            final target = find.byKey(ValueKey('course-tab-$tab'));
            await tester.ensureVisible(target);
            await tester.tap(target);
            await tester.pumpAndSettle();
            if (tab == 1) {
              expect(
                find.byKey(const ValueKey('add-assignment')),
                findsOneWidget,
              );
            } else if (tab == 2) {
              expect(
                find.text(
                  persian ? 'هنوز پروژه‌ای ثبت نشده' : 'No Projects yet',
                ),
                findsOneWidget,
              );
              expect(find.byKey(const ValueKey('add-project')), findsOneWidget);
            } else {
              expect(
                find.text(
                  persian
                      ? 'ثبت این فعالیت هنوز در دسترس نیست.'
                      : 'Creating this activity is not available yet.',
                ),
                findsOneWidget,
              );
            }
            expect(tester.takeException(), isNull);
          }
          await tester.tap(find.byKey(const ValueKey('course-tab-3')));
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('add-assessment')), findsOneWidget);
          final overview = find.byKey(const ValueKey('course-tab-0'));
          await tester.ensureVisible(overview);
          await tester.tap(overview);
          await tester.pumpAndSettle();
          expect(find.text('Room 21'), findsOneWidget);
          if (width == 412) {
            await capture(tester, boundary, 'details-$locale-$theme');
          }
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          await tester.pumpWidget(const SizedBox.shrink());
          await openApp(tester);
          expect(find.text(title), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
