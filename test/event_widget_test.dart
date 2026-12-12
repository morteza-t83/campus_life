import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/forms/event_form.dart';
import 'package:campus_life/localization/event_copy.dart';
import 'package:campus_life/media/poster_picker.dart';
import 'package:campus_life/models/event.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

late Uint8List png;

class FakePicker implements PosterPicker {
  Uint8List? bytes;
  bool fail = false;
  @override
  Future<Uint8List?> pick() async {
    if (fail) throw StateError('Picker failed');
    return bytes;
  }
}

Future<void> settleSave(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
    if (find.byType(EventForm).evaluate().isEmpty) {
      return;
    }
  }
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  late Directory directory;
  late SemesterStore store;
  late File file;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('events-ui-11-');
    file = File('${directory.path}/data.json');
    store = await SemesterStore.open(file);
    await store.completeOnboarding();
  });
  tearDown(() => directory.delete(recursive: true));
  setUpAll(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawColor(const Color(0xFFDBEAFE), BlendMode.src);
    final picture = recorder.endRecording();
    final image = await picture.toImage(400, 240);
    png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
        .asUint8List();
    image.dispose();
    picture.dispose();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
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
  });
  testWidgets('create from Home, edit from Calendar, reload original detail', (
    tester,
  ) async {
    await tester.runAsync(() => store.updatePreferences(locale: 'en'));
    await tester.pumpWidget(
      CampusLifeApp(
        openStore: () async => store,
        posterPicker: FakePicker(),
        now: () => DateTime(2026, 12, 12),
      ),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Add Event'));
    await tester.enterText(
      find.byKey(const ValueKey('event-title')),
      'Independent plan',
    );
    await tester.tap(find.byTooltip('Date'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('event-date')),
      '2026/12/12',
    );
    final selectTime = find.byTooltip('Select time');
    await tester.ensureVisible(selectTime);
    await tester.tap(selectTime);
    await tester.pumpAndSettle();
    final picker = find.byType(TimePickerDialog);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: picker,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), '14');
    await tester.enterText(fields.at(1), '30');
    await tester.tap(find.descendant(of: picker, matching: find.text('OK')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('save-event')));
    await settleSave(tester);
    expect(find.text('Edit Event'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('destination-3')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Week'));
    await tapVisible(tester, find.text('Independent plan'));
    await tapVisible(tester, find.text('Edit Event'));
    await tester.enterText(
      find.byKey(const ValueKey('event-title')),
      'Updated plan',
    );
    await tester.enterText(
      find.byKey(const ValueKey('event-date')),
      '2026/12/13',
    );
    await tapVisible(tester, find.byKey(const ValueKey('save-event')));
    await settleSave(tester);
    expect(find.text('Updated plan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Updated plan'), findsNothing);
    await tapVisible(
      tester,
      find.byKey(const ValueKey('calendar-day-2026-12-13T00:00:00.000Z')),
    );
    await tapVisible(tester, find.text('Updated plan'));
    final reopened = (await tester.runAsync(() => SemesterStore.open(file)))!;
    expect(reopened.events.single.title, 'Updated plan');
    expect(reopened.events.single.dateTime, DateTime(2026, 12, 13, 14, 30));
    expect(reopened.semesters, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      CampusLifeApp(
        openStore: () async => reopened,
        now: () => DateTime(2026, 12, 12),
      ),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Updated plan'));
    expect(find.text('Edit Event'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final width in [320.0, 360.0, 393.0, 412.0]) {
    for (final persian in [true, false]) {
      for (final dark in [true, false]) {
        testWidgets(
          'poster cancel, error, success, remove and form cancel $width $persian $dark',
          (tester) async {
            tester.view.physicalSize = Size(width, 892);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final copy = EventCopy(persian);
            await tester.runAsync(() async {
              await store.updatePreferences(
                locale: persian ? 'fa' : 'en',
                theme: dark ? 'dark' : 'light',
              );
              await store.saveEvent(
                Event(
                  id: 'original',
                  title: 'A long personal Event title for responsive layout',
                  dateTime: DateTime(2026, 12, 12, 14, 30),
                  poster: base64Encode(png),
                ),
              );
            });
            final picker = FakePicker();
            final boundary = GlobalKey();
            await tester.pumpWidget(
              RepaintBoundary(
                key: boundary,
                child: CampusLifeApp(
                  openStore: () async => store,
                  posterPicker: picker,
                  now: () => DateTime(2026, 12, 12),
                ),
              ),
            );
            await tester.pumpAndSettle();
            await tapVisible(tester, find.text(store.events.single.title));
            await tapVisible(tester, find.text(copy.edit));
            expect(find.byType(EventForm), findsOneWidget);
            tester.view.viewInsets = const FakeViewPadding(bottom: 280);
            await tester.pumpAndSettle();
            await tapVisible(
              tester,
              find.byKey(const ValueKey('event-description')),
            );
            await tester.enterText(
              find.byKey(const ValueKey('event-description')),
              persian
                  ? 'توضیحات رویداد دانشگاهی با متن طولانی برای بررسی نمایش و ذخیره اطلاعات'
                  : 'A long description of this personal Event, retained across editing and reload.',
            );
            tester.view.resetViewInsets();
            await tester.pumpAndSettle();
            await tapVisible(tester, find.text(copy.poster));
            expect(find.byType(Image), findsOneWidget);
            picker.fail = true;
            await tapVisible(tester, find.text(copy.poster));
            expect(find.text(copy.posterError), findsOneWidget);
            expect(find.byType(Image), findsOneWidget);
            picker.fail = false;
            picker.bytes = png;
            await tapVisible(tester, find.text(copy.poster));
            expect(find.text(copy.posterError), findsNothing);
            await tapVisible(tester, find.byKey(const ValueKey('save-event')));
            await settleSave(tester);
            expect(find.text(copy.edit), findsOneWidget);
            expect(
              (await tester.runAsync(() => SemesterStore.open(file)))!
                  .events
                  .single
                  .poster,
              base64Encode(png),
            );
            if (width == 412) {
              await tester.runAsync(() async {
                final image =
                    await (boundary.currentContext!.findRenderObject()
                            as RenderRepaintBoundary)
                        .toImage();
                final bytes = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                await Directory('.scratch/campus-life').create(recursive: true);
                await File('.scratch/campus-life/11-event-$persian-$dark.png')
                    .writeAsBytes(bytes!.buffer.asUint8List());
                image.dispose();
              });
            }
            await tapVisible(tester, find.text(copy.edit));
            await tapVisible(tester, find.text(copy.removePoster));
            await tapVisible(tester, find.text(copy.cancel));
            expect(store.events.single.poster, base64Encode(png));
            await tapVisible(tester, find.text(copy.edit));
            await tapVisible(tester, find.text(copy.removePoster));
            await tapVisible(tester, find.byKey(const ValueKey('save-event')));
            await settleSave(tester);
            expect(store.events.single.poster, isNull);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
          },
        );
      }
    }
  }
}
