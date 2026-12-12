import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/screens/data_management_screen.dart';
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
      await (FontLoader(family)
            ..addFont(rootBundle.load('assets/fonts/$path-Regular.ttf'))
            ..addFont(rootBundle.load('assets/fonts/$path-Bold.ttf')))
          .load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  for (final (language, brightness, label, width) in [
    ('fa', Brightness.light, 'دریافت فایل JSON', 412.0),
    ('fa', Brightness.dark, 'دریافت فایل JSON', 412.0),
    ('en', Brightness.light, 'Save JSON file', 320.0),
    ('en', Brightness.dark, 'Save JSON file', 320.0),
  ]) {
    testWidgets(
      'backup controls fit and report outcomes in $language $brightness',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 560));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final store = await tester.runAsync(() async {
          final directory = await Directory.systemTemp.createTemp('backup-ui-');
          addTearDown(() => directory.delete(recursive: true));
          return SemesterStore.open(File('${directory.path}/data.json'));
        });
        var attempt = 0;
        final persian = language == 'fa';
        final copy = SemesterCopy(persian);
        await tester.pumpWidget(
          MaterialApp(
            theme: campusTheme(Locale(language), brightness),
            home: Directionality(
              textDirection: persian ? TextDirection.rtl : TextDirection.ltr,
              child: DataManagementScreen(
                store: store!,
                copy: copy,
                now: () => DateTime.utc(2026, 12, 12),
                save: (String name, Uint8List bytes) async =>
                    switch (attempt++) {
                      0 => false,
                      1 => throw const FileSystemException(),
                      2 => throw PlatformException(code: 'backup_too_large'),
                      _ => true,
                    },
              ),
            ),
          ),
        );
        for (final feedback in [
          copy.choose('خروجی پشتیبان لغو شد.', 'Backup export canceled.'),
          copy.choose(
            'ذخیره فایل پشتیبان ممکن نبود. دوباره تلاش کنید.',
            'Could not save the backup. Please try again.',
          ),
          copy.choose(
            'فایل پشتیبان برای ذخیره در این دستگاه بیش از حد بزرگ است.',
            'The backup is too large to save on this device.',
          ),
          copy.choose('فایل پشتیبان ذخیره شد.', 'Backup saved.'),
        ]) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(find.text(feedback), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  }

  for (final width in [320.0, 360.0, 393.0, 412.0]) {
    testWidgets('restore action and confirmation fit at ${width.toInt()}dp', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 892));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = (await tester.runAsync(() async {
        final directory = await Directory.systemTemp.createTemp('restore-ui-');
        addTearDown(() => directory.delete(recursive: true));
        return SemesterStore.open(File('${directory.path}/data.json'));
      }))!;
      final now = DateTime.utc(2026, 12, 12);
      final boundary = GlobalKey();
      for (final locale in const [Locale('fa'), Locale('en')]) {
        final persian = locale.languageCode == 'fa';
        final copy = SemesterCopy(persian);
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                locale: locale,
                supportedLocales: const [Locale('fa'), Locale('en')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                theme: campusTheme(locale, brightness),
                home: DataManagementScreen(
                  key: ValueKey((locale, brightness)),
                  store: store,
                  copy: copy,
                  now: () => now,
                  pick: () async => utf8.encode(store.backupJson(now)),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          const output = String.fromEnvironment('CAMPUS_RESTORE_SCREENSHOTS');
          if (width == 412 && persian && output.isNotEmpty) {
            await tester.runAsync(() async {
              final box =
                  boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await box.toImage();
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              image.dispose();
              await File('$output/restore-${brightness.name}.png')
                  .writeAsBytes(bytes!.buffer.asUint8List());
            });
          }
          await tester.tap(
            find.text(copy.choose('انتخاب فایل JSON', 'Select JSON file')),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(copy.choose('جایگزینی داده‌ها', 'Replace data')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
      }
    });
  }
}
