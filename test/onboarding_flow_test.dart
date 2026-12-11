import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final capture = Platform.environment['CAMPUS_CAPTURE_STARTUP'] == '1';
  final frame = GlobalKey();
  late Directory directory;
  late File file;

  setUpAll(() async {
    if (!capture) return;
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

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-life-15-');
    file = File('${directory.path}/data.json');
  });
  tearDown(() => directory.delete(recursive: true));

  Future<void> size(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 892);
    await tester.pump();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (!capture) return;
    final boundary =
        frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('.scratch/campus-life/15-$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> mount(
    WidgetTester tester,
    Future<SemesterStore> Function() openStore,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 892);
    tester.view.padding = const FakeViewPadding(top: 32, bottom: 24);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: frame,
        child: CampusLifeApp(openStore: openStore),
      ),
    );
  }

  testWidgets('splash leads to optional setup and Skip reaches empty Home', (
    tester,
  ) async {
    final store = (await tester.runAsync(() => SemesterStore.open(file)))!;
    final opened = Completer<SemesterStore>();
    await mount(tester, () => opened.future);
    expect(find.text('CampusLife v1.0'), findsOneWidget);
    if (capture) {
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/brand/campus_life_logo.png'),
          tester.element(find.text('CampusLife v1.0')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 650));
      await shot(tester, 'splash-light');
    }

    opened.complete(store);
    await tester.pumpAndSettle();
    await shot(tester, 'welcome-light');
    await size(tester, 360);
    await tester.tap(find.text('ورود بدون تنظیمات'));
    await waitForHome(tester, 'اولین نیم‌سال شما');
    expect(store.semesters, isEmpty);

    await tester.pumpWidget(const SizedBox());
    final reopened = (await tester.runAsync(() => SemesterStore.open(file)))!;
    await tester.pumpWidget(CampusLifeApp(openStore: () async => reopened));
    await tester.pumpAndSettle();
    expect(find.text('اولین نیم‌سال شما'), findsOneWidget);
    expect(reopened.semesters, isEmpty);
  });

  testWidgets('Finish applies setup choices and retains an existing Semester', (
    tester,
  ) async {
    final store = (await tester.runAsync(() async {
      final store = await SemesterStore.open(file);
      await store.createSemester(
        title: 'Fall 2026',
        startDate: DateTime.utc(2026, 9, 23),
        endDate: DateTime.utc(2027, 1, 21),
      );
      return store;
    }))!;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final opened = Completer<SemesterStore>();
    await mount(tester, () => opened.future);
    if (capture) {
      await tester.pump(const Duration(milliseconds: 650));
      await shot(tester, 'splash-dark');
    }
    opened.complete(store);
    await tester.pumpAndSettle();
    await shot(tester, 'welcome-dark');
    await tester.tap(find.text('شروع'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تاریک'));
    await tester.pumpAndSettle();
    await shot(tester, 'preferences-dark');
    await tester.tap(find.text('روشن'));
    await tester.pumpAndSettle();
    await shot(tester, 'preferences-light');
    await size(tester, 393);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('شروع'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await size(tester, 320);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await waitForHome(tester, 'Fall 2026');

    await tester.pumpWidget(const SizedBox());
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    final reopened = (await tester.runAsync(() => SemesterStore.open(file)))!;
    await tester.pumpWidget(
      CampusLifeApp(
        openStore: () async => reopened,
        minimumSplashDuration: const Duration(milliseconds: 450),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final loading = find.text('Loading…');
    expect(loading, findsOneWidget);
    expect(Theme.of(tester.element(loading)).brightness, Brightness.dark);
    await tester.pumpAndSettle();
    final term = find.text('Fall 2026');
    expect(term, findsWidgets);
    expect(find.text('Finish'), findsNothing);
    expect(Directionality.of(tester.element(term.first)), TextDirection.ltr);
    expect(Theme.of(tester.element(term.first)).brightness, Brightness.dark);
    expect(reopened.activeSemester!.id, store.activeSemester!.id);
  });
}

Future<void> waitForHome(WidgetTester tester, String title) async {
  final home = find.text(title);
  for (var attempt = 0; attempt < 30 && home.evaluate().isEmpty; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
  }
  expect(home, findsWidgets);
}
