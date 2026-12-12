import 'dart:convert';
import 'dart:io';

import 'package:campus_life/app/campus_life_app.dart';
import 'package:campus_life/models/event.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pin_lock_test.dart' show FakePinStorage;
import 'reminder_test.dart' show FakeScheduler;

Future<void> _enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.byKey(ValueKey('unlock-digit-$digit')));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('confirmed restore reconciles reminders and retains the PIN', (
    tester,
  ) async {
    final storage = FakePinStorage();
    final lock = await storage.open();
    await lock.enable('0123');
    lock.dispose();
    final verifier = storage.record;
    final scheduler = FakeScheduler();
    addTearDown(scheduler.taps.close);
    final data = (await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp('restore-flow-');
      addTearDown(() => directory.delete(recursive: true));
      final local = File('${directory.path}/local.json');
      final store = await SemesterStore.open(local);
      await store.completeOnboarding(locale: 'en', theme: 'light');
      final date = DateTime.utc(2027, 3, 5, 15);
      await store.saveEvent(
        Event(
          id: 'old',
          title: 'Old alert',
          dateTime: date,
          reminderMinutes: 0,
        ),
      );
      final source = await SemesterStore.open(
        File('${directory.path}/source.json'),
      );
      await source.completeOnboarding(locale: 'fa', theme: 'dark');
      await source.saveEvent(
        Event(
          id: 'new',
          title: 'Restored alert',
          dateTime: date,
          reminderMinutes: 30,
        ),
      );
      final backup =
          jsonDecode(source.backupJson(date)) as Map<String, dynamic>;
      backup['pinHash'] = 'foreign-pin';
      backup['settings']['lockEnabled'] = false;
      backup['settings']['biometricSecret'] = 'foreign-biometric';
      backup['events'].single['pinHash'] = 'foreign-pin-in-record';
      return (
        store: store,
        local: local,
        backup: utf8.encode(jsonEncode(backup)),
      );
    }))!;
    const channel = MethodChannel('campus_life/backup');
    final messenger = tester.binding.defaultBinaryMessenger;
    var fileAttempt = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'pick');
      return switch (fileAttempt++) {
        0 => null,
        1 => utf8.encode('{}'),
        2 => throw PlatformException(code: 'backup_too_large'),
        _ => data.backup,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    CampusLifeApp app(SemesterStore store) => CampusLifeApp(
      openStore: () async => store,
      pinStorage: storage,
      reminderScheduler: scheduler,
    );
    await tester.pumpWidget(app(data.store));
    await tester.pumpAndSettle();
    await _enterPin(tester, '0123');
    expect(scheduler.alerts.single.key, 'event:old');
    await tester.tap(find.byKey(const ValueKey('destination-4')));
    await tester.pumpAndSettle();
    final management = find.text('Data Management');
    await tester.scrollUntilVisible(management, 150);
    await tester.tap(management);
    await tester.pumpAndSettle();
    final select = find.text('Select JSON file');
    await tester.ensureVisible(select);

    await tester.tap(select);
    await tester.pumpAndSettle();
    expect(find.text('Restore canceled.'), findsOneWidget);
    await tester.tap(select);
    await tester.pumpAndSettle();
    expect(
      find.text('The backup file is invalid or unsupported.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(select);
    await tester.pumpAndSettle();
    expect(
      find.text('The backup is too large to restore on this device.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(select);
    await tester.pumpAndSettle();
    expect(find.text('Replace app data?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(data.store.events.single.id, 'old');
    expect(scheduler.alerts.single.key, 'event:old');

    await tester.tap(select);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace data'));
    for (
      var attempt = 0;
      attempt < 100 && find.text('داده‌ها بازیابی شدند.').evaluate().isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    final restored = find.text('داده‌ها بازیابی شدند.');
    expect(restored, findsOneWidget);
    expect(Directionality.of(tester.element(restored)), TextDirection.rtl);
    expect(scheduler.alerts.map((alert) => alert.key), ['event:new']);
    expect(
      scheduler.alerts.single.at.toUtc(),
      DateTime.utc(2027, 3, 5, 14, 30),
    );
    expect(storage.record, verifier);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    final reopened = (await tester.runAsync(() async {
      final raw = await data.local.readAsString();
      expect(raw, isNot(contains('foreign')));
      return SemesterStore.open(data.local);
    }))!;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(reopened));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pin-lock-screen')), findsOneWidget);
    await _enterPin(tester, '9999');
    expect(find.byKey(const ValueKey('pin-lock-screen')), findsOneWidget);
    await _enterPin(tester, '0123');
    expect(find.byKey(const ValueKey('destination-4')), findsOneWidget);
  });
}
