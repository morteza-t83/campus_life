import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-life-05-');
    file = File('${directory.path}/data.json');
  });
  tearDown(() => directory.delete(recursive: true));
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

  test('preferences survive reconstruction without losing academic or other settings', () async {
    final store = await SemesterStore.open(file);
    final term = await store.createSemester(
      title: 'Autumn',
      startDate: DateTime.utc(2026, 9, 23),
      endDate: DateTime.utc(2027, 1, 21),
    );
    await store.updatePreferences(
      locale: 'en',
      theme: 'dark',
      weekStart: DateTime.monday,
    );
    await store.updatePreferences(theme: 'light');
    final reopened = await SemesterStore.open(file);
    expect(reopened.settings, {
      'locale': 'en',
      'theme': 'light',
      'weekStart': 1,
    });
    expect(reopened.activeSemester!.id, term.id);
    await expectLater(
      store.updatePreferences(weekStart: 0),
      throwsArgumentError,
    );
    expect((await SemesterStore.open(file)).settings['weekStart'], 1);
  });

  test(
    'failed preference save retains previous settings and permits retry',
    () async {
      final store = await SemesterStore.open(file);
      await Directory('${file.path}.pending').create();
      await expectLater(
        store.updatePreferences(locale: 'en'),
        throwsA(isA<FileSystemException>()),
      );
      expect(store.settings['locale'], 'fa');
      await Directory('${file.path}.pending').delete();
      await store.updatePreferences(locale: 'en');
      expect((await SemesterStore.open(file)).settings['locale'], 'en');
    },
  );

  for (final width in [320.0, 360.0, 393.0, 412.0]) {
    testWidgets('navigation and live preferences survive reload at ${width}dp', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 892);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = (await tester.runAsync(() async {
        final store = await SemesterStore.open(file);
        await store.completeOnboarding();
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
      for (final label in ['برنامه', 'درس‌ها', 'تقویم', 'پروفایل']) {
        await tester.tap(
          find.byKey(
            ValueKey(
              'destination-${['برنامه', 'درس‌ها', 'تقویم', 'پروفایل'].indexOf(label) + 1}',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (label == 'برنامه' || label == 'تقویم') {
          final createSemester = find.widgetWithText(
            TextButton,
            'ایجاد نیم‌سال جدید',
          );
          await tester.ensureVisible(createSemester);
          await tester.pumpAndSettle();
          await tester.tap(createSemester);
          await tester.pumpAndSettle();
          expect(find.byType(Form), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.byType(Form), findsNothing);
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('اولین نیم‌سال شما'), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('destination-4')));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.byKey(const ValueKey('profile-avatar'))).dx,
        lessThan(tester.getCenter(find.text('پروفایل دانشجو')).dx),
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('English').last).style?.fontFamily,
        'Inter',
      );
      await tester.tap(find.text('English').last);
      for (
        var attempt = 0;
        attempt < 30 && store.settings['locale'] != 'en';
        attempt++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      expect(store.settings['locale'], 'en');
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(
        tester.getCenter(find.byKey(const ValueKey('profile-avatar'))).dx,
        lessThan(tester.getCenter(find.text('Student Profile')).dx),
      );
      expect(
        Directionality.of(tester.element(find.text('Appearance'))),
        TextDirection.ltr,
      );
      await tester.tap(find.byKey(const ValueKey('theme-dark')));
      for (
        var attempt = 0;
        attempt < 30 && store.settings['theme'] != 'dark';
        attempt++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      expect(store.settings['theme'], 'dark');
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('Appearance'))).brightness,
        Brightness.dark,
      );
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Monday').last);
      for (
        var attempt = 0;
        attempt < 30 && store.settings['weekStart'] != 1;
        attempt++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      expect(store.settings['weekStart'], 1);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (width == 412) {
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await Directory('.scratch/campus-life').create(recursive: true);
          await File('.scratch/campus-life/05-profile.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.pumpWidget(const SizedBox());
      final reopened = (await tester.runAsync(() => SemesterStore.open(file)))!;
      expect(reopened.settings['weekStart'], 1);
      await tester.pumpWidget(CampusLifeApp(openStore: () async => reopened));
      await tester.pumpAndSettle();
      expect(find.text('Your first Semester'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.text('Your first Semester'))).brightness,
        Brightness.dark,
      );
      expect(find.byKey(const ValueKey('current-date')), findsOneWidget);
    });
  }
}
