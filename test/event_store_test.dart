import 'dart:convert';
import 'dart:io';

import 'package:campus_life/models/event.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:campus_life/localization/event_copy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('events-11-');
    file = File('${directory.path}/data.json');
  });
  tearDown(() => directory.delete(recursive: true));
  test(
    'Events round-trip every category without a Course or Semester',
    () async {
      final store = await SemesterStore.open(file);
      for (final category in EventCategory.values) {
        await store.saveEvent(
          Event(
            id: category.name,
            title: ' Workshop ',
            description: 'Bring notes',
            dateTime: DateTime(2026, 12, 12, 14, 30),
            location: 'https://example.org/meeting',
            organizer: 'Student union',
            category: category,
            poster: base64Encode([1, 2, 3]),
            reminderMinutes: 30,
          ),
        );
      }
      await store.updatePreferences(locale: 'en');
      final reopened = await SemesterStore.open(file);
      expect(reopened.semesters, isEmpty);
      expect(reopened.events, hasLength(7));
      expect(reopened.events.map((e) => e.category), EventCategory.values);
      final event = reopened.events.last;
      expect(event.title, 'Workshop');
      expect(event.description, 'Bring notes');
      expect(event.location, 'https://example.org/meeting');
      expect(event.organizer, 'Student union');
      expect(event.dateTime, DateTime(2026, 12, 12, 14, 30));
      expect(event.poster, 'AQID');
      expect(event.reminderMinutes, 30);
      await reopened.saveEvent(
        Event(id: event.id, title: 'Changed', dateTime: event.dateTime),
      );
      final updated = await SemesterStore.open(file);
      expect(updated.events, hasLength(7));
      expect(updated.events.last.title, 'Changed');
      expect(updated.events.last.poster, isNull);
      expect(updated.events.last.reminderMinutes, isNull);
    },
  );
  test('failed save preserves committed Event and permits retry', () async {
    final store = await SemesterStore.open(file);
    final event = Event(
      id: 'stable',
      title: 'Original',
      dateTime: DateTime(2026),
    );
    await store.saveEvent(event);
    await Directory('${file.path}.pending').create();
    await expectLater(
      store.saveEvent(
        Event(id: 'stable', title: 'Changed', dateTime: DateTime(2027)),
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(store.events.single.title, 'Original');
    expect((await SemesterStore.open(file)).events.single.title, 'Original');
    await Directory('${file.path}.pending').delete();
    await store.saveEvent(
      Event(id: 'stable', title: 'Changed', dateTime: DateTime(2027)),
    );
    expect((await SemesterStore.open(file)).events.single.title, 'Changed');
  });
  test('localized dates and clock input retain the scheduled day and time', () {
    const fa = EventCopy(true);
    const en = EventCopy(false);
    expect(fa.parseDate('۱۴۰۵/۰۹/۲۱'), DateTime.utc(2026, 12, 12));
    expect(fa.parseTime('۱۴:۳۰'), (14, 30));
    expect(en.parseTime('24:00'), isNull);
    expect(en.parseTime('12:60'), isNull);
    expect(en.parseTime('-1:00'), isNull);
    expect(
      () => Event(id: 'a', title: ' ', dateTime: DateTime(2026)),
      throwsArgumentError,
    );
  });
}
