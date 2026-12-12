import 'dart:io';
import 'dart:ui' as ui;

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/models/event.dart';
import 'package:campus_life/screens/app_shell.dart';
import 'package:campus_life/screens/event_screen.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pin_lock_test.dart' show FakePinStorage;
import 'reminder_test.dart' show FakeScheduler;

const _lockScreen = ValueKey('pin-lock-screen');

class _ColdSelectionScheduler extends FakeScheduler {
  _ColdSelectionScheduler(this.initialSelection);

  final String initialSelection;

  @override
  Stream<String> get selections async* {
    yield initialSelection;
    yield* super.selections;
  }
}

Future<SemesterStore> _open(
  WidgetTester tester, {
  String locale = 'en',
  String theme = 'light',
}) async => (await tester.runAsync(() async {
  final dir = await Directory.systemTemp.createTemp();
  addTearDown(() => dir.delete(recursive: true));
  final store = await SemesterStore.open(File('${dir.path}/data.json'));
  await store.completeOnboarding(locale: locale, theme: theme);
  return store;
}))!;

Future<void> _enter(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    final key = find.byKey(ValueKey('unlock-digit-$digit'));
    await tester.ensureVisible(key);
    await tester.tap(key);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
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

  testWidgets('activate through settings and require the PIN on cold opening', (
    tester,
  ) async {
    final storage = FakePinStorage();
    final store = await _open(tester);
    CampusLifeApp app() => CampusLifeApp(
      openStore: () async => store,
      pinStorage: storage,
      authenticateBiometrically: (_, _) async => false,
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('destination-4')));
    await tester.pumpAndSettle();
    final settings = find.byKey(const ValueKey('app-lock-settings'));
    await tester.scrollUntilVisible(settings, 180);
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.textContaining('there is no in-app recovery'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '0123');
    await tester.enterText(fields.at(1), '0124');
    await tester.tap(find.text('Enable Lock'));
    await tester.pumpAndSettle();
    expect(find.text('The PINs do not match.'), findsOneWidget);
    expect(storage.record, isNull);
    await tester.enterText(fields.at(1), '۰۱۲۳');
    await tester.tap(find.text('Enable Lock'));
    await tester.pumpAndSettle();
    expect(find.text('On · Change PIN'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byKey(_lockScreen), findsOneWidget);
    expect(find.byType(AppShell, skipOffstage: false), findsNothing);
    await _enter(tester, '9999');
    expect(find.text('Incorrect PIN. Try again.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(_lockScreen), findsOneWidget);
    final biometrics = find.text('Unlock with biometrics');
    await tester.ensureVisible(biometrics);
    await tester.tap(biometrics);
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter your PIN'), findsOneWidget);
    await _enter(tester, '0123');
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('a PIN change can be authorized with biometrics', (tester) async {
    final storage = FakePinStorage();
    await (await storage.open()).enable('0123');
    final store = await _open(tester);
    var authenticated = false;
    await tester.pumpWidget(
      CampusLifeApp(
        openStore: () async => store,
        pinStorage: storage,
        authenticateBiometrically: (_, _) async => authenticated,
      ),
    );
    await tester.pumpAndSettle();
    await _enter(tester, '0123');
    await tester.tap(find.byKey(const ValueKey('destination-4')));
    await tester.pumpAndSettle();
    final settings = find.byKey(const ValueKey('app-lock-settings'));
    await tester.scrollUntilVisible(settings, 180);
    await tester.tap(settings);
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '4567');
    await tester.enterText(fields.at(2), '4567');
    final saveWithPin = find.text('Save PIN');
    await tester.ensureVisible(saveWithPin);
    await tester.tap(saveWithPin);
    await tester.pumpAndSettle();
    expect(find.text('Enter four digits.'), findsOneWidget);
    final save = find.text('Save with biometrics');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await storage.open()).unlock('0123'), isTrue);
    expect(find.textContaining('Enter your current PIN'), findsOneWidget);
    authenticated = true;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final reopened = await storage.open();
    expect(reopened.unlock('0123'), isFalse);
    expect(reopened.unlock('4567'), isTrue);
  });

  testWidgets(
    'cold opening and a long absence gate notification entry until unlock',
    (tester) async {
      final storage = FakePinStorage();
      await (await storage.open()).enable('0123');
      final store = await _open(tester);
      final event = Event(
        id: store.newEventId(),
        title: 'Private Seminar',
        dateTime: DateTime(2027, 1, 2),
        reminderMinutes: 30,
      );
      await tester.runAsync(() => store.saveEvent(event));
      final selection = 'event:${event.id}';
      final scheduler = _ColdSelectionScheduler(selection);
      addTearDown(scheduler.taps.close);
      var now = DateTime(2027, 1, 1);
      var biometricAttempt = 0;
      await tester.pumpWidget(
        CampusLifeApp(
          openStore: () async => store,
          pinStorage: storage,
          reminderScheduler: scheduler,
          authenticateBiometrically: (_, _) async {
            biometricAttempt++;
            if (biometricAttempt == 1) return false;
            if (biometricAttempt == 2) throw StateError('Unavailable');
            return true;
          },
          now: () => now,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen, skipOffstage: false), findsNothing);
      await _enter(tester, '9999');
      expect(find.byType(EventScreen, skipOffstage: false), findsNothing);
      await _enter(tester, '0123');
      expect(find.text('Private Seminar'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      Future<void> background(Duration duration) async {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        // The first transition into the background defines the interval.
        now = now.add(const Duration(seconds: 1));
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        now = now.add(duration - const Duration(seconds: 1));
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
      }

      await background(const Duration(seconds: 29));
      expect(find.byKey(_lockScreen), findsNothing);
      await background(const Duration(seconds: 30));
      expect(find.byKey(_lockScreen), findsNothing);
      await background(const Duration(seconds: 30, milliseconds: 1));
      expect(find.byKey(_lockScreen), findsOneWidget);
      scheduler.taps.add(selection);
      await tester.pumpAndSettle();
      expect(find.byType(EventScreen, skipOffstage: false), findsNothing);
      await _enter(tester, '9999');
      expect(find.text('Private Seminar'), findsNothing);
      final biometrics = find.text('Unlock with biometrics');
      for (var attempt = 0; attempt < 3; attempt++) {
        expect(find.byType(EventScreen, skipOffstage: false), findsNothing);
        await tester.ensureVisible(biometrics);
        await tester.tap(biometrics);
        await tester.pumpAndSettle();
      }
      expect(find.byType(EventScreen), findsOneWidget);
      expect(find.text('Private Seminar'), findsOneWidget);
    },
  );

  for (final (width, locale, theme) in [
    (320.0, 'fa', 'dark'),
    (360.0, 'en', 'light'),
    (393.0, 'en', 'dark'),
    (412.0, 'fa', 'light'),
    (412.0, 'fa', 'dark'),
  ]) {
    testWidgets('locked keypad fits ${width}dp in $locale $theme', (
      tester,
    ) async {
      final storage = FakePinStorage();
      await (await storage.open()).enable('0123');
      final store = await _open(tester, locale: locale, theme: theme);
      tester.view.physicalSize = Size(width, 892);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final capture = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: capture,
          child: CampusLifeApp(
            openStore: () async => store,
            pinStorage: storage,
            authenticateBiometrically: (_, _) async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_lockScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('unlock-digit-0')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      final output = Platform.environment['CAMPUS_LOCK_SCREENSHOTS'];
      if (output != null) {
        await tester.runAsync(() async {
          final boundary =
              capture.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          final picture = await boundary.toImage();
          try {
            final png = (await picture.toByteData(
              format: ui.ImageByteFormat.png,
            ))!;
            await File('$output/lock-${width.toInt()}-$locale-$theme.png')
                .writeAsBytes(png.buffer.asUint8List());
          } finally {
            picture.dispose();
          }
        });
      }
      await _enter(tester, '0123');
      expect(find.byType(AppShell), findsOneWidget);
    });
  }
}
