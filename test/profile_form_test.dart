import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:campus_life/forms/profile_form.dart';
import 'package:campus_life/localization/semester_copy.dart';
import 'package:campus_life/media/poster_picker.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:campus_life/theme/campus_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePicker implements PosterPicker {
  Uint8List? bytes;
  bool fails = false;
  @override
  Future<Uint8List?> pick() async {
    if (fails) throw StateError('selection failed');
    return bytes;
  }
}

void main() {
  for (final persian in [false, true]) {
    for (final dark in [false, true]) {
      for (final width in [320.0, 360.0, 393.0, 412.0]) {
        testWidgets(
          'edit/cancel/image/reload fa=$persian dark=$dark width=$width',
          (tester) async {
            tester.view.physicalSize = Size(width, 892);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            addTearDown(tester.view.resetViewInsets);
            final directory = (await tester.runAsync(
              () => Directory.systemTemp.createTemp('profile-ui-'),
            ))!;
            addTearDown(() => directory.delete(recursive: true));
            final file = File('${directory.path}/data.json');
            final store = (await tester.runAsync(
              () => SemesterStore.open(file),
            ))!;
            final picker = FakePicker();
            final copy = SemesterCopy(persian);
            Future<void> open() async {
              await tester.pumpWidget(
                MaterialApp(
                  theme: campusTheme(
                    Locale(persian ? 'fa' : 'en'),
                    dark ? Brightness.dark : Brightness.light,
                  ),
                  home: Builder(
                    builder: (context) => Scaffold(
                      body: TextButton(
                        onPressed: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (context) => Directionality(
                              textDirection: persian
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              child: ProfileForm(
                                store: store,
                                copy: copy,
                                picker: picker,
                              ),
                            ),
                          ),
                        ),
                        child: const Text('Open Profile'),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              await tester.tap(find.text('Open Profile'));
              await tester.pumpAndSettle();
            }

            await open();
            await tester.enterText(
              find.byKey(const ValueKey('profile-name')),
              'Sara',
            );
            await tester.enterText(
              find.byKey(const ValueKey('profile-field')),
              'Computer science and engineering with a long academic field name',
            );
            await tester.enterText(
              find.byKey(const ValueKey('profile-faculty')),
              'Faculty of engineering and applied sciences with a long name',
            );
            await tester.enterText(
              find.byKey(const ValueKey('profile-number')),
              '12345',
            );
            tester.view.viewInsets = const FakeViewPadding(bottom: 300);
            await tester.pumpAndSettle();
            picker.bytes = base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScLbtAAAAABJRU5ErkJggg==',
            );
            await tester.ensureVisible(
              find.byKey(const ValueKey('profile-image')),
            );
            await tester.tap(find.byKey(const ValueKey('profile-image')));
            await tester.pumpAndSettle();
            picker.bytes = null;
            await tester.tap(find.byKey(const ValueKey('profile-image')));
            await tester.pumpAndSettle();
            picker.fails = true;
            await tester.tap(find.byKey(const ValueKey('profile-image')));
            await tester.pumpAndSettle();
            expect(find.byKey(const ValueKey('profile-error')), findsOneWidget);
            await tester.ensureVisible(
              find.byKey(const ValueKey('profile-save')),
            );
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const ValueKey('profile-save')));
            for (
              var attempt = 0;
              attempt < 50 && store.profile.name != 'Sara';
              attempt++
            ) {
              await tester.pump(const Duration(milliseconds: 50));
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 30)),
              );
            }
            await tester.pumpAndSettle();
            final reopened = (await tester.runAsync(
              () => SemesterStore.open(file),
            ))!;
            expect(reopened.profile.name, 'Sara');
            expect(reopened.profile.image, isNotNull);
            expect(find.byType(ProfileForm), findsNothing);
            await tester.pumpWidget(const SizedBox());
            await open();
            await tester.enterText(
              find.byKey(const ValueKey('profile-name')),
              'Discard',
            );
            await tester.ensureVisible(
              find.byKey(const ValueKey('profile-cancel')),
            );
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const ValueKey('profile-cancel')));
            await tester.pumpAndSettle();
            expect(find.byType(ProfileForm), findsNothing);
            expect(
              (await tester.runAsync(() => SemesterStore.open(file)))!
                  .profile
                  .name,
              'Sara',
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
