import 'dart:async';

import 'package:flutter/widgets.dart';

import '../storage/semester_store.dart';
import 'reminder_scheduler.dart';

class ReminderCoordinator with WidgetsBindingObserver {
  ReminderCoordinator({
    required SemesterStore store,
    required ReminderScheduler? scheduler,
    required void Function(String) onSelection,
  }) : _store = store,
       _scheduler = scheduler {
    if (scheduler == null) {
      _status.value = ReminderStatus.unavailable;
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _storeChanges = store.changes.listen((_) => _reconcile());
    _selections = scheduler.selections.listen(
      onSelection,
      onError: (Object error) {
        if (!_disposed) _status.value = ReminderStatus.unavailable;
      },
    );
    unawaited(_reconcile());
  }

  final SemesterStore _store;
  final ReminderScheduler? _scheduler;
  final _status = ValueNotifier<ReminderStatus?>(null);
  ValueNotifier<ReminderStatus?> get status => _status;

  StreamSubscription<void>? _storeChanges;
  StreamSubscription<String>? _selections;
  bool _disposed = false;
  bool _reconciling = false;
  bool _reconcileAgain = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_reconcile());
  }

  Future<void> _reconcile() async {
    final scheduler = _scheduler;
    if (_disposed || scheduler == null) return;
    if (_reconciling) {
      _reconcileAgain = true;
      return;
    }
    _reconciling = true;
    do {
      _reconcileAgain = false;
      final status = await reconcileReminders(_store, scheduler);
      if (!_disposed) _status.value = status;
    } while (!_disposed && _reconcileAgain);
    _reconciling = false;
  }

  Future<void> requestPermission() async {
    try {
      if (_status.value != ReminderStatus.failed) {
        await _scheduler?.requestPermission();
      }
      await _reconcile();
    } catch (_) {
      if (!_disposed) _status.value = ReminderStatus.failed;
    }
  }

  void dispose() {
    _disposed = true;
    if (_scheduler != null) WidgetsBinding.instance.removeObserver(this);
    unawaited(_storeChanges?.cancel());
    unawaited(_selections?.cancel());
    _status.dispose();
  }
}
