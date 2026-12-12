import 'dart:async';

import 'package:campus_life/reminders/reminder_scheduler.dart';

class FakeScheduler implements ReminderScheduler {
  ReminderStatus status = ReminderStatus.scheduled;
  List<ReminderAlert> alerts = [];
  final taps = StreamController<String>.broadcast();
  int permissionRequests = 0;

  @override
  Future<ReminderStatus> reconcile(
    List<ReminderAlert> desired, {
    required bool persian,
  }) async {
    alerts = desired;
    return status;
  }

  @override
  Future<void> requestPermission() async {
    permissionRequests++;
    status = ReminderStatus.scheduled;
  }

  @override
  Stream<String> get selections => taps.stream;
}
