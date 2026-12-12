import 'package:campus_life/forms/semester_date_picker.dart';
import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/theme/campus_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
  });

  for (final persian in [true, false]) {
    final calendar = persian ? 'Jalali' : 'Gregorian';
    for (final brightness in Brightness.values) {
      for (final width in [320.0, 360.0, 393.0, 412.0]) {
        testWidgets(
          '$calendar ${brightness.name} date picker fits both digits at $width dp',
          (tester) async {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = Size(width, 892);
            addTearDown(tester.view.resetDevicePixelRatio);
            addTearDown(tester.view.resetPhysicalSize);
            final copy = SemesterCopy(persian);
            final initial = DateTime.utc(2026, 3, 25);
            DateTime? selection;
            await tester.pumpWidget(
              MaterialApp(
                theme: campusTheme(Locale(persian ? 'fa' : 'en'), brightness),
                builder: (context, child) => Directionality(
                  textDirection: persian
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: child!,
                ),
                home: Scaffold(
                  body: Builder(
                    builder: (context) => TextButton(
                      onPressed: () async {
                        selection = await pickSemesterDate(
                          context,
                          copy,
                          initial,
                        );
                      },
                      child: const Text('Open picker'),
                    ),
                  ),
                ),
              ),
            );
            await tester.tap(find.text('Open picker'));
            await tester.pumpAndSettle();
            final dialog = find.byType(Dialog);
            for (var day = 10; day <= 31; day++) {
              final dayLabel = find.descendant(
                of: dialog,
                matching: find.text(copy.number(day)),
              );
              expect(dayLabel, findsOneWidget);
              final paragraph = tester.renderObject<RenderParagraph>(dayLabel);
              final firstDigit = paragraph.getBoxesForSelection(
                const TextSelection(baseOffset: 0, extentOffset: 1),
              );
              final secondDigit = paragraph.getBoxesForSelection(
                const TextSelection(baseOffset: 1, extentOffset: 2),
              );
              expect(firstDigit, hasLength(1), reason: 'Day $day first digit');
              expect(
                secondDigit,
                hasLength(1),
                reason: 'Day $day second digit',
              );
              expect(
                secondDigit.single.top,
                firstDigit.single.top,
                reason: 'Day $day must fit on one line',
              );
              // Selection boxes can extend slightly past the line metrics.
              final paintBounds = paragraph.paintBounds.inflate(1);
              for (final digit in [firstDigit.single, secondDigit.single]) {
                expect(paintBounds.contains(digit.toRect().topLeft), isTrue);
                expect(
                  paintBounds.contains(digit.toRect().bottomRight),
                  isTrue,
                );
              }
            }
            await tester.tap(find.text(copy.number(29)));
            await tester.pumpAndSettle();
            if (!persian) {
              await tester.tap(find.text('OK'));
              await tester.pumpAndSettle();
            }
            expect(
              selection,
              persian ? DateTime.utc(2026, 4, 18) : DateTime(2026, 3, 29),
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
