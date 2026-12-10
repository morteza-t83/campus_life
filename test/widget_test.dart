import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late File file;
  final boundaryKey = GlobalKey();

  setUpAll(() async {
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    for (final family in ['B Nazanin', 'Inter']) {
      final path = family == 'Inter' ? 'inter/Inter' : 'b_nazanin/BNazanin';
      final loader = FontLoader(family);
      for (final weight in ['Regular', 'Bold']) {
        loader.addFont(rootBundle.load('assets/fonts/$path-$weight.ttf'));
      }
      await loader.load();
    }
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-life-ui-04-');
    file = File('${directory.path}/data.json');
  });
  tearDown(() => directory.delete(recursive: true));

  Future<SemesterStore> open(
    WidgetTester tester, {
    String locale = 'fa',
    String theme = 'light',
  }) async {
    final store = await tester.runAsync(() async {
      if (!await file.exists()) {
        await file.writeAsString(
          jsonEncode({
            'version': 1,
            'settings': {'locale': locale, 'theme': theme},
            'semesters': [],
          }),
        );
      }
      return SemesterStore.open(file);
    });
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: CampusLifeApp(openStore: () async => store!),
      ),
    );
    await tester.pumpAndSettle();
    return store!;
  }

  Future<void> capture(WidgetTester tester, String name) async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final output = File('.scratch/campus-life/ticket-04-$name.png');
      await output.parent.create(recursive: true);
      await output.writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  for (final locale in ['fa', 'en']) {
    testWidgets(
      '$locale Semester date fields allow typing and calendar selection',
      (tester) async {
        await open(tester, locale: locale);
        final copy = SemesterCopy(locale == 'fa');
        await tester.tap(find.text(copy.add));
        await tester.pumpAndSettle();
        for (final index in [1, 2]) {
          final field = tester.widget<EditableText>(
            find.descendant(
              of: find.byType(TextFormField).at(index),
              matching: find.byType(EditableText),
            ),
          );
          expect(field.keyboardType, TextInputType.text);
        }
        for (final label in [copy.start, copy.end]) {
          await tester.tap(find.byTooltip(label));
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          await tester.tap(find.text(copy.cancel).last);
          await tester.pumpAndSettle();
        }
        await tester.enterText(
          find.byType(TextFormField).at(1),
          copy.persian ? '۱۴۰۵/۰۷/۰۱' : '2026/09/23',
        );
        await tester.tap(find.byTooltip(copy.start));
        await tester.pumpAndSettle();
        await tester.tap(find.text(copy.persian ? '۱۵' : '24').first);
        await tester.pumpAndSettle();
        if (!copy.persian) {
          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();
        }
        final start = tester.widget<TextFormField>(
          find.byType(TextFormField).at(1),
        );
        expect(
          start.controller!.text,
          copy.persian ? '۱۴۰۵/۰۷/۱۵' : '2026/09/24',
        );
      },
    );
  }

  testWidgets(
    'first-run creation, validation and restart recover the saved Semester',
    (tester) async {
      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = await open(tester);
      const copy = SemesterCopy(true);
      expect(
        Directionality.of(tester.element(find.text(copy.emptyTitle))),
        TextDirection.rtl,
      );
      await tester.tap(find.text(copy.add));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, copy.add));
      await tester.pumpAndSettle();
      expect(find.text(copy.requiredTitle), findsOneWidget);
      expect(find.text(copy.invalidDate), findsNWidgets(2));
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'نیم‌سال اول ۱۴۰۵',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '۱۴۰۵/۰۷/۰۱');
      await tester.enterText(find.byType(TextFormField).at(2), '۱۴۰۵/۰۶/۳۱');
      await tester.tap(find.widgetWithText(FilledButton, copy.add));
      await tester.pumpAndSettle();
      expect(find.text(copy.invalidOrder), findsOneWidget);
      expect(store.activeSemester, isNull);
      await tester.enterText(find.byType(TextFormField).at(2), '۱۴۰۵/۱۱/۰۱');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await capture(tester, 'fa-light-form');
      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(FilledButton, copy.add));
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (store.activeSemester == null &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(store.activeSemester, isNotNull);
      });
      await tester.pumpAndSettle();
      expect(find.text('نیم‌سال اول ۱۴۰۵'), findsOneWidget);
      expect(find.text(copy.current), findsOneWidget);
      expect(find.text(copy.add), findsNothing);
      final id = store.activeSemester!.id;
      await capture(tester, 'fa-light-active');
      await tester.pumpWidget(const SizedBox());
      final reopened = await open(tester);
      expect(reopened.activeSemester!.id, id);
      expect(find.text('نیم‌سال اول ۱۴۰۵'), findsOneWidget);
      expect(find.text('۱۴۰۵/۰۷/۰۱ — ۱۴۰۵/۱۱/۰۱'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    },
  );

  testWidgets('cancel and system back leave the first-run store empty', (
    tester,
  ) async {
    final store = await open(tester, locale: 'en', theme: 'dark');
    await tester.tap(find.text('Create Semester'));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(Form))),
      TextDirection.ltr,
    );
    expect(
      Theme.of(tester.element(find.byType(Form))).brightness,
      Brightness.dark,
    );
    await tester.enterText(find.byType(TextFormField).first, 'Unsaved term');
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Semester'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved term'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Your first Semester'), findsOneWidget);
    expect(store.activeSemester, isNull);
    final reopened = await tester.runAsync(() => SemesterStore.open(file));
    expect(reopened!.semesters, isEmpty);
  });

  testWidgets('load failure offers retry without replacing persisted data', (
    tester,
  ) async {
    await tester.runAsync(() => file.writeAsString('{broken'));
    var attempts = 0;
    await tester.pumpWidget(
      CampusLifeApp(
        openStore: () async {
          attempts++;
          throw const FormatException('unreadable');
        },
      ),
    );
    await tester.pumpAndSettle();
    const copy = SemesterCopy(true);
    expect(find.text(copy.loadError), findsOneWidget);
    await tester.tap(find.text(copy.retry));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(await tester.runAsync(file.readAsString), '{broken');
  });

  testWidgets(
    'save failure keeps input, blocks back while saving, and can retry',
    (tester) async {
      final store = await open(tester, locale: 'en');
      final blocker = Directory('${file.path}.pending');
      await tester.runAsync(() => blocker.create());
      await tester.tap(find.text('Create Semester'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Autumn term');
      await tester.enterText(find.byType(TextFormField).at(1), '2026/09/23');
      await tester.enterText(find.byType(TextFormField).at(2), '2027/01/21');
      await tester.tap(find.widgetWithText(FilledButton, 'Create Semester'));
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Saving…'))
            .onPressed,
        isNull,
      );
      await tester.binding.handlePopRoute();
      expect(find.byType(Form), findsOneWidget);
      for (
        var i = 0;
        i < 100 &&
            find.text('Could not save. Please try again.').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      expect(find.text('Could not save. Please try again.'), findsOneWidget);
      expect(find.text('Autumn term'), findsOneWidget);
      expect(store.activeSemester, isNull);
      await tester.runAsync(() => blocker.delete());
      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(FilledButton, 'Create Semester'));
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (store.activeSemester == null &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(store.activeSemester, isNotNull);
      });
      await tester.pumpAndSettle();
      expect(find.text('Current term'), findsOneWidget);
      expect(find.text('Autumn term'), findsOneWidget);
      expect(find.text('2026/09/23 — 2027/01/21'), findsOneWidget);
    },
  );
  for (final locale in ['fa', 'en']) {
    for (final theme in ['light', 'dark']) {
      for (final width in [320.0, 360.0, 393.0, 412.0]) {
        testWidgets(
          '$locale $theme form and active term at ${width.toInt()}dp support long text and keyboard',
          (tester) async {
            tester.view.physicalSize = Size(width, 720);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            addTearDown(tester.view.resetViewInsets);
            final store = await open(tester, locale: locale, theme: theme);
            final copy = SemesterCopy(locale == 'fa');
            await tester.tap(find.text(copy.add));
            await tester.pumpAndSettle();
            await tester.enterText(
              find.byType(TextFormField).first,
              copy.titleHint * 8,
            );
            await tester.enterText(
              find.byType(TextFormField).at(1),
              copy.dateHint,
            );
            await tester.enterText(find.byType(TextFormField).at(2), 'invalid');
            tester.view.viewInsets = const FakeViewPadding(bottom: 280);
            await tester.pumpAndSettle();
            await tester.ensureVisible(
              find.widgetWithText(FilledButton, copy.add),
            );
            await tester.tap(find.widgetWithText(FilledButton, copy.add));
            await tester.pumpAndSettle();
            expect(find.text(copy.invalidDate), findsOneWidget);
            expect(store.activeSemester, isNull);
            expect(tester.takeException(), isNull);
            tester.view.resetViewInsets();
            await tester.enterText(
              find.byType(TextFormField).at(2),
              copy.persian ? '۱۴۰۵/۱۱/۰۱' : '2027/01/21',
            );
            FocusManager.instance.primaryFocus?.unfocus();
            await tester.pumpAndSettle();
            if (width == 412) await capture(tester, '$locale-$theme-long-form');
            await tester.runAsync(
              () => store.createSemester(
                title: copy.titleHint * 8,
                startDate: DateTime.utc(2026, 9, 23),
                endDate: DateTime.utc(2027, 1, 21),
              ),
            );
            await tester.pumpWidget(const SizedBox());
            await open(tester);
            expect(find.text(copy.titleHint * 8), findsOneWidget);
            await tester.ensureVisible(find.text(copy.noCourses));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            if (width == 412) {
              await capture(tester, '$locale-$theme-long-active');
            }
          },
        );
      }
    }
  }
}
