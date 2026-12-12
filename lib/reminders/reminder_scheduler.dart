import 'package:flutter/services.dart';

import '../localization/reminder_copy.dart';
import '../localization/semester_copy.dart';
import '../models/activity.dart';
import '../models/reminder_timing.dart';
import '../storage/semester_store.dart';

enum ReminderStatus { scheduled, denied, unavailable, failed, approximate }

typedef ReminderAlert = ({
  String key,
  ActivityType type,
  DateTime at,
  String title,
  String body,
});

abstract interface class ReminderScheduler {
  Future<ReminderStatus> reconcile(
    List<ReminderAlert> desired, {
    required bool persian,
  });
  Future<void> requestPermission();
  Stream<String> get selections;
}

class AndroidReminderScheduler implements ReminderScheduler {
  static const _channel = MethodChannel('campus_life/reminders');
  static const _selections = EventChannel('campus_life/reminder_selections');

  @override
  Future<ReminderStatus> reconcile(
    List<ReminderAlert> desired, {
    required bool persian,
  }) async {
    final status = await _channel.invokeMethod<String>('reconcile', {
      'persian': persian,
      'alerts': [
        for (final alert in desired)
          {
            'key': alert.key,
            'type': alert.type.name,
            'title': alert.title,
            'body': alert.body,
            'at': alert.at.millisecondsSinceEpoch,
          },
      ],
    });
    return ReminderStatus.values.byName(status!);
  }

  @override
  Future<void> requestPermission() => _channel.invokeMethod('permission');

  @override
  Stream<String> get selections =>
      _selections.receiveBroadcastStream().cast<String>();
}

Iterable<Activity> reminderSources(SemesterStore store) => activitySources(
  store,
  store.activeCourses.map((course) => course.id).toSet(),
);

int reminderDefault(SemesterStore store) =>
    store.settings['reminderDefault'] as int? ?? reminderOff;

int? reminderOverride(SemesterStore store, Activity source) =>
    source.type == ActivityType.event
    ? source.reminderMinutes
    : (store.settings['reminderOverrides'] as Map?)?[activityKey(source)]
          as int?;

int reminderMinutes(SemesterStore store, Activity source) =>
    reminderOverride(store, source) ?? reminderDefault(store);

Future<ReminderStatus> reconcileReminders(
  SemesterStore store,
  ReminderScheduler scheduler,
) async {
  final desired = <ReminderAlert>[];
  final copy = SemesterCopy(store.settings['locale'] != 'en');
  final courses = {
    for (final course in store.activeCourses) course.id: course.title,
  };
  for (final source in activitySources(store, courses.keys.toSet())) {
    final minutes = reminderMinutes(store, source);
    if (source.completed || minutes < 0) continue;
    final at = source.date.subtract(Duration(minutes: minutes));
    // The device decides whether an elapsed trigger still has a pending alarm.
    final content = reminderCopy(copy, source, courses[source.courseId], at);
    desired.add((
      key: activityKey(source),
      type: source.type,
      at: at,
      title: content.title,
      body: content.body,
    ));
  }
  try {
    return await scheduler.reconcile(desired, persian: copy.persian);
  } on MissingPluginException {
    return ReminderStatus.unavailable;
  } catch (_) {
    return ReminderStatus.failed;
  }
}
