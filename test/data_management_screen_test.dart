import 'dart:io';
import 'dart:typed_data';

import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/screens/data_management_screen.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:campus_life/theme/campus_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
